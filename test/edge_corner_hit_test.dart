//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _route = 'a';
// A small corner target (like an exit button) and a pointer so large that the old, pointer-clamped hit center (never closer than
// pointer size / 2 = 40 px to an edge) cannot reach it, neither with the default point-in-rect check nor with a 0.3 overlap factor.
const _buttonSize = Size(20, 20);
const _pointerSizePref = 80.0;

/// Mounts one [GazeButton] flush in the corner given by [alignment] plus the real [GazePointerView].
Future<GazeInteractiveState> _mount(
  WidgetTester tester, {
  Alignment alignment = Alignment.bottomLeft,
  GazePointerState? pointerState,
  bool useOverlapPredicate = false,
  bool snap = true,
}) async {
  SharedPreferences.setMockInitialValues({'gazeInteractiveGazePointerSize': _pointerSizePref});
  final state = GazeInteractiveState(settingsStore: SharedPreferencesGazeSettingsStore(await SharedPreferences.getInstance()))..snapActive = snap;
  if (useOverlapPredicate) {
    // Same shape of predicate the Skyle app uses: the element must overlap a scaled-down pointer circle.
    state.predicate = (element, pointer, itemRoute, currentRoute) =>
        itemRoute == currentRoute && element.overlaps(pointer, factor: 0.3) ? PredicateReturnState.gaze : PredicateReturnState.none;
  }
  await tester.pumpWidget(
    GazeContext(
      state: state,
      child: MaterialApp(
        home: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Align(
                alignment: alignment,
                child: SizedBox.fromSize(
                  size: _buttonSize,
                  child: GazeButton(
                    onTap: () {},
                    properties: GazeButtonProperties(route: _route, borderRadius: BorderRadius.zero, innerPadding: EdgeInsets.zero),
                  ),
                ),
              ),
              GazePointerView(state: pointerState),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
  state.currentRoute = _route;
  await tester.pump(const Duration(milliseconds: 1));
  return state;
}

/// Feeds [gaze] and reports whether the button is currently looked at: snapped by the snap runtime, or (snap off) entered by the sweep. The gaze
/// point is wiggled by 10 px first so the sweep's movement gate never swallows it.
Future<bool> _looksAtButton(WidgetTester tester, GazeInteractiveState state, Offset gaze) async {
  state
    ..leaveAllGazeViews()
    ..resetSnap()
    ..onGaze(gaze + const Offset(10, 10))
    ..onGaze(gaze);
  await tester.pump(const Duration(milliseconds: 1));
  if (state.snapActive) return state.snapView.value.targetRect != null;
  return state.currentGazeViews.any((e) => e.route == _route);
}

void main() {
  // snap: the snap runtime (the sweep does not enter selectables); the other two modes are the hit-test sweep used while snap is off.
  for (final mode in ['snap', 'default predicate', 'overlap predicate']) {
    final snap = mode == 'snap';
    final useOverlapPredicate = mode == 'overlap predicate';
    group(mode, () {
      testWidgets('a button flush in the bottom-left corner is hit at and beyond the corner', (tester) async {
        final state = await _mount(tester, useOverlapPredicate: useOverlapPredicate, snap: snap);
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        // Sanity: far away from the corner nothing is hit.
        expect(await _looksAtButton(tester, state, Offset(screen.width / 2, screen.height / 2)), isFalse);
        // Exactly in the corner: the pointer is drawn clamped fully on screen, but the hit-test point must reach the corner. Without the fix
        // the hit center never got closer than 40 px (half of the 80 px pointer) to an edge and missed the 20x20 button here.
        expect(await _looksAtButton(tester, state, Offset(0, screen.height)), isTrue, reason: 'gaze exactly at the bottom-left corner');
        expect(await _looksAtButton(tester, state, Offset(1, screen.height - 1)), isTrue, reason: 'gaze 1 px inside the corner');
        // Slightly outside the screen (calibration error, tracker noise).
        expect(await _looksAtButton(tester, state, Offset(-10, screen.height + 10)), isTrue, reason: 'gaze outside the bottom-left corner');
        expect(await _looksAtButton(tester, state, Offset(-10, screen.height - 10)), isTrue, reason: 'gaze left of the left edge');
        expect(await _looksAtButton(tester, state, Offset(10, screen.height + 10)), isTrue, reason: 'gaze below the bottom edge');
        await tester.pump(const Duration(seconds: 2)); // lets the cursor idle timer started by onGaze run out
      });

      for (final alignment in [Alignment.topLeft, Alignment.topRight, Alignment.bottomRight]) {
        testWidgets('a button flush in the $alignment corner is hit (Rect.contains is exclusive on the right/bottom edge)', (tester) async {
          final state = await _mount(tester, alignment: alignment, useOverlapPredicate: useOverlapPredicate, snap: snap);
          final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
          final corner = Offset(alignment.x < 0 ? 0 : screen.width, alignment.y < 0 ? 0 : screen.height);
          expect(await _looksAtButton(tester, state, corner), isTrue, reason: 'gaze exactly at the corner');
          final outside = corner + Offset(alignment.x < 0 ? -10 : 10, alignment.y < 0 ? -10 : 10);
          expect(await _looksAtButton(tester, state, outside), isTrue, reason: 'gaze outside the corner');
          await tester.pump(const Duration(seconds: 2));
        });
      }
    });
  }

  testWidgets('the fixation action fires at the screen-clamped hit point, not at the clamped pointer center', (tester) async {
    Offset? actionAt;
    final state = await _mount(
      tester,
      pointerState: GazePointerState(type: GazePointerType.active, onAction: (offset) => actionAt = offset),
    );
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final gaze = Offset(-10, screen.height + 10);
    state
      ..onGaze(Offset(10, screen.height - 10))
      ..onGaze(gaze)
      ..onFixation();
    // Keep the gaze coming while the fixation animation (default 1.8 s) runs, otherwise the 100 ms cursor idle timeout resets it.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      state.onGaze(gaze);
    }
    await tester.pump(const Duration(milliseconds: 50));
    expect(actionAt, isNotNull);
    // Clamped to the screen (right/bottom edge 0.5 px inside), not 26 px inside like the drawn active pointer.
    expect(actionAt!.dx, 0);
    expect(actionAt!.dy, screen.height - 0.5);
    await tester.pump(const Duration(seconds: 2));
  });
}
