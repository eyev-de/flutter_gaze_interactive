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
Future<GazeInteractiveState> _mount(
  WidgetTester tester, {
  required GazeButtonProperties properties,
  Size size = const Size(60, 40),
  bool useOverlapPredicate = false,
  bool snap = true,
}) async {
  SharedPreferences.setMockInitialValues({'gazeInteractiveGazePointerSize': _pointerSizePref});
  final state = GazeInteractiveState(settingsStore: SharedPreferencesGazeSettingsStore(await SharedPreferences.getInstance()))..snapActive = snap;
  if (useOverlapPredicate) {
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

/// Feeds [gaze] and reports whether the button is currently looked at: snapped by the snap runtime, or (snap off) entered by the sweep (the gaze
/// is wiggled first so the sweep's movement gate lets it pass).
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

GazeButtonProperties _properties({
  BorderRadius borderRadius = const BorderRadius.vertical(bottom: Radius.circular(20)),
  EdgeInsets gazeHitInsets = EdgeInsets.zero,
  BorderRadius? gazeHitBorderRadius,
}) => GazeButtonProperties(
  route: _route,
  borderRadius: borderRadius,
  gazeHitInsets: gazeHitInsets,
  gazeHitBorderRadius: gazeHitBorderRadius,
  innerPadding: EdgeInsets.zero,
);

void main() {
  // snap: the snap runtime (the sweep does not enter selectables); the other two modes are the hit-test sweep used while snap is off.
  for (final mode in ['snap', 'default predicate', 'overlap predicate']) {
    final snap = mode == 'snap';
    final useOverlapPredicate = mode == 'overlap predicate';
    group(mode, () {
      testWidgets('gazeHitInsets reach the strip next to the screen edge with a non-rounded hit shape', (tester) async {
        final state = await _mount(
          tester,
          properties: _properties(
            gazeHitInsets: const EdgeInsets.only(bottom: _gap),
            gazeHitBorderRadius: BorderRadius.zero,
          ),
          useOverlapPredicate: useOverlapPredicate,
          snap: snap,
        );
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        expect(await _looksAtButton(tester, state, Offset(screen.width / 2, screen.height / 2)), isFalse);
        expect(await _looksAtButton(tester, state, Offset(0, screen.height)), isTrue, reason: 'gaze exactly at the corner');
        expect(await _looksAtButton(tester, state, Offset(-10, screen.height + 10)), isTrue, reason: 'gaze outside the corner');
        expect(await _looksAtButton(tester, state, Offset(30, screen.height + 10)), isTrue, reason: 'gaze below the bottom edge');
        await tester.pump(const Duration(seconds: 2));
      });

      testWidgets('without gazeHitInsets the same gaze does not hit the button', (tester) async {
        final state = await _mount(tester, properties: _properties(), useOverlapPredicate: useOverlapPredicate, snap: snap);
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        expect(await _looksAtButton(tester, state, Offset(0, screen.height)), isFalse, reason: 'gaze exactly at the corner');
        expect(await _looksAtButton(tester, state, Offset(-10, screen.height + 10)), isFalse, reason: 'gaze outside the corner');
        expect(await _looksAtButton(tester, state, Offset(30, screen.height + 10)), isFalse, reason: 'gaze below the bottom edge');
        await tester.pump(const Duration(seconds: 2));
      });
    });
  }

  // The snap runtime resolves targets by their rectangle: the hit shape corner radius only applies to the hit-test sweep (snap off).
  group('gazeHitBorderRadius (sweep, snap off)', () {
    // A big bottom radius so the corner gap is larger than the 0.3-scaled pointer circle (12 px radius) at the corner.
    const bigRadius = BorderRadius.vertical(bottom: Radius.circular(60));
    const bigSize = Size(120, 100);

    testWidgets('null: the rounded visual corner is used for the hit shape', (tester) async {
      final state = await _mount(
        tester,
        properties: _properties(
          borderRadius: bigRadius,
          gazeHitInsets: const EdgeInsets.only(bottom: _gap),
        ),
        size: bigSize,
        useOverlapPredicate: true,
        snap: false,
      );
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(await _looksAtButton(tester, state, Offset(0, screen.height)), isFalse, reason: 'corner gap of the rounded hit shape');
      expect(await _looksAtButton(tester, state, Offset(-10, screen.height + 10)), isFalse, reason: 'outside the rounded corner gap');
      // Far enough from the corner the rounded shape is reached again.
      expect(await _looksAtButton(tester, state, Offset(60, screen.height)), isTrue, reason: 'bottom edge, away from the corner');
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('BorderRadius.zero: the same gaze hits the non-rounded hit shape', (tester) async {
      final state = await _mount(
        tester,
        properties: _properties(
          borderRadius: bigRadius,
          gazeHitInsets: const EdgeInsets.only(bottom: _gap),
          gazeHitBorderRadius: BorderRadius.zero,
        ),
        size: bigSize,
        useOverlapPredicate: true,
        snap: false,
      );
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(await _looksAtButton(tester, state, Offset(0, screen.height)), isTrue, reason: 'corner');
      expect(await _looksAtButton(tester, state, Offset(-10, screen.height + 10)), isTrue, reason: 'outside the corner');
      await tester.pump(const Duration(seconds: 2));
    });
  });
}
