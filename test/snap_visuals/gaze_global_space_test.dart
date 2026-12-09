//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/widgets/snap/gaze_global_space.dart';

final _boundaryKey = GlobalKey();

/// A square at the GLOBAL position (200, 100), drawn inside a [GazeGlobalSpace] placed at [origin]. A repaint boundary between the root and the space
/// caches the space's layer, so a move of the space alone does not repaint it by itself.
Widget _app(ValueListenable<Offset> origin) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: RepaintBoundary(
      key: _boundaryKey,
      child: Stack(
        children: [
          ValueListenableBuilder<Offset>(
            valueListenable: origin,
            builder: (context, value, child) => Positioned(
              left: value.dx,
              top: value.dy,
              width: 300,
              height: 300,
              child: RepaintBoundary(child: child),
            ),
            child: const GazeGlobalSpace(
              child: Stack(
                clipBehavior: Clip.none,
                children: [Positioned(left: 200, top: 100, width: 20, height: 20, child: ColoredBox(color: Colors.red))],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Future<bool> _painted(WidgetTester tester, Offset point) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_boundaryKey));
  final alpha = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    return data!.getUint8((point.dy.round() * image.width + point.dx.round()) * 4 + 3);
  });
  return alpha! > 0;
}

void main() {
  testWidgets('what the child draws at a global point appears there, wherever the space sits', (tester) async {
    final origin = ValueNotifier(const Offset(40, 60));
    await tester.pumpWidget(_app(origin));
    expect(tester.getTopLeft(find.byType(ColoredBox)), const Offset(200, 100));
    expect(await _painted(tester, const Offset(210, 110)), isTrue);
    expect(await _painted(tester, const Offset(250, 170)), isFalse);
  });

  testWidgets('a space that only moved (cached layer above it) is repainted within a frame', (tester) async {
    final origin = ValueNotifier(const Offset(40, 60));
    await tester.pumpWidget(_app(origin));
    origin.value = const Offset(90, 20);
    await tester.pump();
    // The geometry follows at once ...
    expect(tester.getTopLeft(find.byType(ColoredBox)), const Offset(200, 100));
    // ... the cached layer is repainted by the next frame at the latest.
    await tester.pump();
    expect(await _painted(tester, const Offset(210, 110)), isTrue);
    expect(await _painted(tester, const Offset(210 + 50, 110 - 40)), isFalse, reason: 'not at the position the old transform would give');
  });

  testWidgets('detaching and attaching again keeps a single watch and does not throw', (tester) async {
    final origin = ValueNotifier(const Offset(40, 60));
    await tester.pumpWidget(_app(origin));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_app(origin));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(await _painted(tester, const Offset(210, 110)), isTrue);
  });
}
