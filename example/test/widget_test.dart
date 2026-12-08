//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:example/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';

void main() {
  testWidgets('navigates between the example pages', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = GazeInteractiveState(settingsStore: InMemoryGazeSettingsStore());
    await tester.pumpWidget(GazeContext(state: state, child: const MyApp()));
    await tester.pump();

    // Pointer & Snap is the start page, with its route active; the navigation lists it first.
    expect(find.text('Pointer style'), findsOneWidget);
    expect(find.text('Passive'), findsOneWidget);
    expect(state.currentRoute, '/pointer-snap');
    final labels = ['Pointer & Snap', 'Buttons', 'Keyboards', 'Settings'];
    final tops = [for (final label in labels) tester.getTopLeft(find.text(label).first).dy];
    expect(tops, [...tops]..sort());

    await tester.tap(find.text('Buttons'));
    await tester.pump();
    expect(find.text('Example Switch Button'), findsOneWidget);
    expect(state.currentRoute, '/buttons');

    await tester.tap(find.text('Settings'));
    await tester.pump();
    expect(find.text('Dwell time'), findsOneWidget);
    expect(find.text('Key colors'), findsOneWidget);
    expect(state.currentRoute, '/settings');

    await tester.tap(find.text('Keyboards'));
    await tester.pump();
    expect(find.text('Gaze text field'), findsOneWidget);
    expect(find.text('Keyboard variants'), findsOneWidget);
    expect(state.currentRoute, '/keyboards');
  });

  testWidgets('the history pointer draws a trail while the gaze moves', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = GazeInteractiveState(settingsStore: InMemoryGazeSettingsStore());
    await tester.pumpWidget(GazeContext(state: state, child: const MyApp()));
    await tester.pump();

    final circles = find.byWidgetPredicate((widget) => widget.runtimeType.toString() == 'PointerCircle');
    await tester.tap(find.text('History'));
    await tester.pump();
    for (var i = 0; i < 10; i++) {
      state.onGaze(Offset(700.0 + i * 20, 500));
      await tester.pump(const Duration(milliseconds: 50));
    }
    // The pointer head plus one fading circle per sample.
    expect(circles.evaluate().length, greaterThan(5));
    // Let the fade-out timers finish.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a dwell step of the settings page changes the setting', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = GazeInteractiveState(settingsStore: InMemoryGazeSettingsStore());
    await tester.pumpWidget(GazeContext(state: state, child: const MyApp()));
    await tester.pump();

    await tester.tap(find.text('Settings'));
    await tester.pump();
    // The first slider is the standard dwell: the 600 ms step is the second one (400, 600, ...).
    await tester.tap(find.text('600').first);
    await tester.pump();
    expect(state.currentSettings.duration, 600);
  });
}
