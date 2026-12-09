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
const _pointerSizePref = 80.0;
// The visual box ends this far above the bottom screen edge.
const _gap = 20.0;

/// Mounts one [GazeButton] whose visual box ends [_gap] px above the bottom-left screen corner, plus the real [GazePointerView].
Future<GazeInteractiveState> _mount(WidgetTester tester, {required GazeButtonProperties properties, Size size = const Size(60, 40)}) async {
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
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: _gap),
                  child: SizedBox.fromSize(
                    size: size,
                    child: GazeButton(onTap: () {}, properties: properties),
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

/// Feeds [gaze] and reports whether the snap runtime currently snaps onto the button (the gaze is wiggled first).
Future<bool> _looksAtButton(WidgetTester tester, GazeInteractiveState state, Offset gaze) async {
  state
    ..leaveAllGazeViews()
    ..snap.reset()
    ..onGaze(gaze + const Offset(10, 10))
    ..onGaze(gaze);
  await tester.pump(const Duration(milliseconds: 1));
  return state.snap.view.value.targetRect != null;
}

GazeButtonProperties _properties({
  BorderRadius borderRadius = const BorderRadius.vertical(bottom: Radius.circular(20)),
  EdgeInsets gazeHitInsets = EdgeInsets.zero,
}) => GazeButtonProperties(route: _route, borderRadius: borderRadius, gazeHitInsets: gazeHitInsets, innerPadding: EdgeInsets.zero);

void main() {
  group('snap', () {
    testWidgets('gazeHitInsets reach the strip next to the screen edge', (tester) async {
      final state = await _mount(
        tester,
        properties: _properties(gazeHitInsets: const EdgeInsets.only(bottom: _gap)),
      );
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(await _looksAtButton(tester, state, Offset(screen.width / 2, screen.height / 2)), isFalse);
      expect(await _looksAtButton(tester, state, Offset(0, screen.height)), isTrue, reason: 'gaze exactly at the corner');
      expect(await _looksAtButton(tester, state, Offset(-10, screen.height + 10)), isTrue, reason: 'gaze outside the corner');
      expect(await _looksAtButton(tester, state, Offset(30, screen.height + 10)), isTrue, reason: 'gaze below the bottom edge');
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('without gazeHitInsets the same gaze does not hit the button', (tester) async {
      final state = await _mount(tester, properties: _properties());
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(await _looksAtButton(tester, state, Offset(0, screen.height)), isFalse, reason: 'gaze exactly at the corner');
      expect(await _looksAtButton(tester, state, Offset(-10, screen.height + 10)), isFalse, reason: 'gaze outside the corner');
      expect(await _looksAtButton(tester, state, Offset(30, screen.height + 10)), isFalse, reason: 'gaze below the bottom edge');
      await tester.pump(const Duration(seconds: 2));
    });
  });
}
