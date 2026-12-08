//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:example/pages/pointer_snap_page.dart';
import 'package:example/theme/example_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';

/// Pumps the Pointer & Snap page alone (without the navigation rail) at [size] and returns the layout errors (overflows) it reported.
Future<List<String>> _pumpPage(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final errors = <String>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (details) => errors.add(details.exceptionAsString());
  addTearDown(() => FlutterError.onError = previous);

  final state = GazeInteractiveState(settingsStore: GazeInMemorySettingsStore());
  await tester.pumpWidget(
    GazeContext(
      state: state,
      child: ProviderScope(
        child: MaterialApp(
          theme: ExampleTheme.data(),
          home: const Scaffold(body: PointerSnapPage()),
        ),
      ),
    ),
  );
  await tester.pump();
  return errors;
}

/// The size of the reset button: the 72 px high box around the "Reset to default" label.
Size _resetButtonSize(WidgetTester tester) {
  final boxes = find.ancestor(of: find.text('Reset to default'), matching: find.byType(SizedBox)).evaluate();
  return boxes.map((e) => tester.getSize(find.byWidget(e.widget))).firstWhere((size) => size.height == 72);
}

void main() {
  for (final size in const [Size(320, 700), Size(360, 800), Size(1376, 1032)]) {
    testWidgets('the Pointer & Snap page does not overflow at ${size.width.toInt()} dp', (WidgetTester tester) async {
      final errors = await _pumpPage(tester, size);

      expect(find.text('Pointer style'), findsOneWidget);
      expect(errors, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the reset button sits next to the heading on a wide screen and below it on a phone', (WidgetTester tester) async {
    await _pumpPage(tester, const Size(1376, 1032));
    final heading = find.text('Pointer style');
    final reset = find.text('Reset to default');
    expect((tester.getCenter(reset).dy - tester.getCenter(heading).dy).abs(), lessThan(1));
    // The button keeps its full size on the wide screen.
    expect(_resetButtonSize(tester), const Size(300, 72));

    await _pumpPage(tester, const Size(360, 800));
    expect(tester.getTopLeft(reset).dy, greaterThan(tester.getBottomLeft(heading).dy));
    expect(_resetButtonSize(tester), const Size(300, 72));
  });
}
