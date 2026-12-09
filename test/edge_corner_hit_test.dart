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
Future<GazeInteractiveState> _mount(WidgetTester tester, {Alignment alignment = Alignment.bottomLeft}) async {
  SharedPreferences.setMockInitialValues({'gazeInteractiveGazePointerSize': _pointerSizePref});
  final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(await SharedPreferences.getInstance()));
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
              GazePointerView(),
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

/// Feeds [gaze] and reports whether the snap runtime currently snaps onto the button. The gaze point is wiggled by 10 px first.
Future<bool> _looksAtButton(WidgetTester tester, GazeInteractiveState state, Offset gaze) async {
  state
    ..leaveAllGazeViews()
    ..snap.reset()
    ..onGaze(gaze + const Offset(10, 10))
    ..onGaze(gaze);
  await tester.pump(const Duration(milliseconds: 1));
  return state.snap.view.value.targetRect != null;
}

void main() {
  group('snap', () {
    testWidgets('a button flush in the bottom-left corner is hit at and beyond the corner', (tester) async {
      final state = await _mount(tester);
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
        final state = await _mount(tester, alignment: alignment);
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
