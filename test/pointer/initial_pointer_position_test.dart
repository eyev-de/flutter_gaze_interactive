//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/widgets/pointer/view/pointer_view.provider.dart';
import 'package:gaze_interactive/src/widgets/pointer/gaze_pointer_type.enum.dart';
import 'package:gaze_interactive/src/widgets/snap/gaze_snap_highlight.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _route = 'a';

class _Run {
  _Run(this.state, this.taps);
  final GazeInteractiveState state;
  final ValueNotifier<int> taps;
}

/// A button right at the default start position of the pointer, so an initial placement that resolved targets would snap or activate it.
Widget _content(ValueNotifier<int> taps) => Positioned.fromRect(
  rect: Rect.fromCenter(center: GazePointerView.defaultInitialPosition, width: 200, height: 100),
  child: GazeButton(
    onTap: () => taps.value++,
    properties: GazeButtonProperties(route: _route, text: const Text('Center'), animationDuration: 200, innerPadding: EdgeInsets.zero),
  ),
);

Future<_Run> _mount(WidgetTester tester, {required bool appLevel}) async {
  SharedPreferences.setMockInitialValues({});
  final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(await SharedPreferences.getInstance()));
  final taps = ValueNotifier(0);
  state.routeFilter = (itemRoute, currentRoute) => itemRoute == null || itemRoute == currentRoute;
  final pointer = GazePointerView();
  await tester.pumpWidget(
    GazeContext(
      state: state,
      child: MaterialApp(
        // App-level: above the navigator (no ModalRoute). Route-level: inside the page.
        builder: appLevel ? (context, child) => Stack(children: [child!, pointer]) : null,
        home: Scaffold(
          body: Stack(fit: StackFit.expand, children: [_content(taps), if (!appLevel) pointer]),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
  state.currentRoute = _route;
  await tester.pump(const Duration(milliseconds: 1));
  await tester.pump(const Duration(milliseconds: 1));
  return _Run(state, taps);
}

void main() {
  for (final appLevel in [true, false]) {
    final label = appLevel ? 'app-level' : 'route-level';

    testWidgets('$label: the pointer starts at its initial position before any gaze, without snapping or activating anything', (tester) async {
      final run = await _mount(tester, appLevel: appLevel);
      final size = run.state.ref.read(pointerSizeProvider(type: GazePointerType.passive));
      const center = GazePointerView.defaultInitialPosition;
      expect(run.state.pointers.hasGaze, isFalse);
      expect(run.state.snap.view.value.rawGaze, center);
      expect(run.state.snap.view.value.targetRect, isNull);
      expect(run.state.ref.read(pointerOffsetProvider), center - Offset(size / 2, size / 2));
      expect(tester.widget<GazeSnapHighlight>(find.byType(GazeSnapHighlight)).rawGaze, center);
      // Let the dwell time pass: the initial placement must not have started anything.
      await tester.pump(const Duration(seconds: 2));
      expect(run.taps.value, 0);
      expect(run.state.snap.view.value.targetRect, isNull);
      expect(run.state.snap.view.value.progress, 0);
      expect(run.state.snap.view.value.fireTick, 0);
    });

    testWidgets('$label: a gaze sample moves the pointer as before and it stays there after a relayout', (tester) async {
      final run = await _mount(tester, appLevel: appLevel);
      run.state.onGaze(const Offset(100, 100));
      await tester.pump(const Duration(milliseconds: 20));
      expect(run.state.pointers.hasGaze, isTrue);
      expect(run.state.snap.view.value.rawGaze, const Offset(100, 100));
      final offset = run.state.ref.read(pointerOffsetProvider);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1000, 800);
      addTearDown(tester.view.reset);
      await tester.pump(const Duration(milliseconds: 20));
      expect(run.state.snap.view.value.rawGaze, const Offset(100, 100));
      expect(run.state.ref.read(pointerOffsetProvider), offset);
      await tester.pump(const Duration(seconds: 2));
    });
  }

  testWidgets('a resize before the first gaze keeps the pointer inside the view', (tester) async {
    final run = await _mount(tester, appLevel: true);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(150, 120);
    addTearDown(tester.view.reset);
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump(const Duration(milliseconds: 20));
    expect(run.state.snap.view.value.rawGaze, const Offset(150, 120));
    await tester.pump(const Duration(seconds: 2));
  });
}
