//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/widgets/snap/gaze_global_space.dart';
import 'package:gaze_interactive/src/widgets/snap/gaze_snap_highlight_box.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _route = 'a';

/// A small snap target at a fixed GLOBAL position, so that the pointer view (and its highlight layer) can sit somewhere else.
const _targetRect = Rect.fromLTWH(300, 300, 40, 40);

/// Where the pointer view is placed: global != local for everything inside it.
const _viewOrigin = Offset(50, 80);

final _boundaryKey = GlobalKey();
final _targetKey = GlobalKey();

Widget _target() => Positioned.fromRect(
  rect: _targetRect,
  child: GazeTarget(
    wrappedKey: _targetKey,
    properties: GazeTargetProperties(route: _route, borderRadius: BorderRadius.zero, durationMs: 600000),
    wrappedWidget: const SizedBox.expand(),
  ),
);

Future<GazeInteractiveState> _state() async {
  SharedPreferences.setMockInitialValues({});
  final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(await SharedPreferences.getInstance()));
  state.diagnosticNowMs = () => 100000;
  state.routeFilter = (itemRoute, currentRoute) => itemRoute == null || itemRoute == currentRoute;
  return state;
}

/// Keeps the gaze on the target for [duration] (a resting gaze releases the snap after 100 ms).
Future<void> _gaze(WidgetTester tester, GazeInteractiveState state, Duration duration) async {
  for (var elapsed = Duration.zero; elapsed < duration; elapsed += const Duration(milliseconds: 20)) {
    state.onGaze(_targetRect.center);
    await tester.pump(const Duration(milliseconds: 20));
  }
}

/// Lets the idle timer of the gaze run out.
Future<void> _release(WidgetTester tester) => tester.pump(const Duration(seconds: 2));

/// Snaps the gaze onto the target and lets the morph and hop animations settle.
Future<void> _snap(WidgetTester tester, GazeInteractiveState state) async {
  state.currentRoute = _route;
  // The runtime reads these settings lazily; watch them once before the first gaze sample like a running app does.
  state.ref.read(state.recoverTime);
  state.ref.read(state.reselectionAcceleration);
  await tester.pump(const Duration(milliseconds: 1));
  await _gaze(tester, state, const Duration(milliseconds: 600));
  expect(state.snap.view.value.targetRect, _targetRect);
}

Rect _boxRect(WidgetTester tester) => tester.getRect(find.byType(GazeSnapHighlightBox));

/// The layer-local center of the drawn box: its global center in the coordinates of the snap layer (the global space itself, whose own frame is local).
Offset _localBoxCenter(WidgetTester tester) {
  final layer = tester.renderObject<RenderBox>(find.byType(GazeGlobalSpace));
  return layer.globalToLocal(_boxRect(tester).center);
}

/// Whether the painted pixel at the global [point] has any color: the box is translucent-filled, the rest of the test scene is transparent.
Future<bool> _painted(WidgetTester tester, Offset point) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_boundaryKey));
  final alpha = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final index = (point.dy.round() * image.width + point.dx.round()) * 4;
    return data!.getUint8(index + 3);
  });
  return alpha! > 0;
}

Widget _app(GazeInteractiveState state, Widget Function(Widget pointer) place) {
  return GazeContext(
    state: state,
    child: MaterialApp(
      home: Scaffold(
        body: RepaintBoundary(
          key: _boundaryKey,
          child: Stack(children: [_target(), place(GazePointerView())]),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('the highlight sits on the target in the first frame although the pointer view is offset', (tester) async {
    final state = await _state();
    await tester.pumpWidget(_app(state, (pointer) => Positioned(left: _viewOrigin.dx, top: _viewOrigin.dy, width: 500, height: 450, child: pointer)));
    await _snap(tester, state);

    // Global: concentric with the target (the box is the target plus its dwell outset).
    expect(_boxRect(tester).center, _targetRect.center);
    // Local: the layer-local position is the global one minus the view's origin.
    expect(_localBoxCenter(tester), _targetRect.center - _viewOrigin);
    expect(await _painted(tester, _targetRect.center), isTrue);
    expect(await _painted(tester, _targetRect.center + _viewOrigin), isFalse, reason: 'nothing at the unconverted position');
    await _release(tester);
  });

  testWidgets('the highlight follows the pointer view when it moves without rebuilding the layer', (tester) async {
    final state = await _state();
    final offset = ValueNotifier(_viewOrigin);
    // The pointer view is the builder's child: moving it relayouts / repaints it, nothing rebuilds the pointer view or its snap layer.
    final pointer = GazePointerView();
    await tester.pumpWidget(
      GazeContext(
        state: state,
        child: MaterialApp(
          home: Scaffold(
            body: RepaintBoundary(
              key: _boundaryKey,
              child: Stack(
                children: [
                  _target(),
                  ValueListenableBuilder<Offset>(
                    valueListenable: offset,
                    child: pointer,
                    builder: (context, value, child) => Positioned(left: value.dx, top: value.dy, width: 500, height: 450, child: child!),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await _snap(tester, state);
    expect(_localBoxCenter(tester), _targetRect.center - _viewOrigin);

    offset.value = const Offset(120, 30);
    await tester.pump();
    // The geometry is right in the very frame the view moved, ...
    expect(_boxRect(tester).center, _targetRect.center);
    expect(_localBoxCenter(tester), _targetRect.center - const Offset(120, 30));
    // ... and so is what is painted.
    expect(await _painted(tester, _targetRect.center), isTrue);
    expect(await _painted(tester, _targetRect.center + const Offset(120, 30)), isFalse);
    await _release(tester);
  });

  testWidgets('remounting the pointer view under a different parent does not throw', (tester) async {
    final state = await _state();
    Widget app(Widget Function(Widget pointer) wrap) => _app(state, (pointer) => wrap(pointer));
    await tester.pumpWidget(app((pointer) => Positioned.fill(child: pointer)));
    await _snap(tester, state);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      app(
        (pointer) => Positioned(
          left: 20,
          top: 40,
          width: 600,
          height: 500,
          child: Padding(padding: const EdgeInsets.all(10), child: pointer),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(_boxRect(tester).center, _targetRect.center);

    await tester.pumpWidget(app((pointer) => Positioned(left: 0, top: 0, child: SizedBox(width: 300, height: 300, child: pointer))));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(_boxRect(tester).center, _targetRect.center);
    await _release(tester);
  });
}
