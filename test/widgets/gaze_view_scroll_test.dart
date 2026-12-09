//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The view is 400 x 400 at the top left; with the default scroll areas of 0.3 the strips are 120 deep.
const _size = 400.0;
const _zoneDepth = 120.0;

class _Scroll {
  _Scroll(this.direction, this.speed);
  final GazeScrollDirection direction;
  final double speed;
}

Future<(GazeInteractiveState, List<_Scroll>)> _mount(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(await SharedPreferences.getInstance()));
  final scrolls = <_Scroll>[];
  await tester.pumpWidget(
    GazeContext(
      state: state,
      child: MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: _size,
            height: _size,
            child: GazeView(route: 'a', onScroll: (direction, speed) => scrolls.add(_Scroll(direction, speed)), child: const SizedBox.expand()),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
  // A pointer view that feeds the sweep like GazePointerView does; the sweep enters the GazeView, which then gets the gaze.
  state
    ..currentRoute = 'a'
    ..register(GazePointerData(key: GlobalKey(), onGaze: (position) => state.onPointerMove(position, const Size(20, 20))));
  await tester.pump(const Duration(milliseconds: 1));
  return (state, scrolls);
}

/// The speed of the single scroll command the gaze at [gaze] triggers.
double _speedAt(GazeInteractiveState state, List<_Scroll> scrolls, Offset gaze, GazeScrollDirection direction) {
  scrolls.clear();
  state.onGaze(gaze);
  expect(scrolls, isNotEmpty, reason: 'no scroll at $gaze');
  expect(scrolls.last.direction, direction);
  return scrolls.last.speed;
}

/// Lets the idle and gaze loss timers that every gaze sample starts run out.
Future<void> _settle(WidgetTester tester) => tester.pump(const Duration(seconds: 10));

void main() {
  group('GazeView scroll speed grows towards the outer edge', () {
    testWidgets('horizontal: left and right', (tester) async {
      final (state, scrolls) = await _mount(tester);
      final max = state.ref.read(state.scrollFactor);
      // The gaze rect is 3 px wide; its outer edge is measured.
      final leftNear = _speedAt(state, scrolls, const Offset(100, 200), GazeScrollDirection.left);
      final leftFar = _speedAt(state, scrolls, const Offset(20, 200), GazeScrollDirection.left);
      expect(leftFar, greaterThan(leftNear));
      expect(leftFar, closeTo((_zoneDepth - 18.5) / _zoneDepth * max, 1e-9));
      final rightNear = _speedAt(state, scrolls, const Offset(300, 200), GazeScrollDirection.right);
      final rightFar = _speedAt(state, scrolls, const Offset(380, 200), GazeScrollDirection.right);
      expect(rightFar, greaterThan(rightNear));
      expect(rightFar, closeTo((381.5 - (_size - _zoneDepth)) / _zoneDepth * max, 1e-9));
      await _settle(tester);
    });

    testWidgets('vertical: up and down', (tester) async {
      final (state, scrolls) = await _mount(tester);
      final upNear = _speedAt(state, scrolls, const Offset(200, 100), GazeScrollDirection.up);
      final upFar = _speedAt(state, scrolls, const Offset(200, 20), GazeScrollDirection.up);
      expect(upFar, greaterThan(upNear));
      final downNear = _speedAt(state, scrolls, const Offset(200, 300), GazeScrollDirection.down);
      final downFar = _speedAt(state, scrolls, const Offset(200, 380), GazeScrollDirection.down);
      expect(downFar, greaterThan(downNear));
      await _settle(tester);
    });
  });
}
