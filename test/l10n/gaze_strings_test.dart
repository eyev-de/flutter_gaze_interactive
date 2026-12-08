//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';

Future<void> _pumpCopyButton(
  WidgetTester tester, {
  GazeStrings? strings,
  String? label,
  GazeKeyboardUtilityButton Function(GazeKeyboardState state, String? label)? button,
}) async {
  final state = GazeKeyboardState(controller: TextEditingController(), route: 'test', selectedKeyboardPlatformType: GazeKeyboardPlatformType.desktop);
  Widget app = MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: 100,
        height: 100,
        child: button?.call(state, label) ?? GazeKeyboardCopyButton(state: state, node: FocusNode(), label: label),
      ),
    ),
  );
  if (strings != null) app = GazeStringsScope(strings: strings, child: app);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: GazeInMemorySettingsStore()))],
      child: app,
    ),
  );
}

void main() {
  group('GazeStrings', () {
    test('defaults are English', () {
      const strings = GazeStrings();
      expect(strings.copy, 'Copy');
      expect(strings.copyAll, 'Copy All');
      expect(strings.paste, 'Paste');
      expect(strings.enterKey, 'Enter');
      expect(strings.cancel, 'Cancel');
    });

    test('the weekdays start on Monday and spell Wednesday correctly', () {
      final weekdays = const GazeStrings().weekdays;
      expect(weekdays, ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN']);
    });

    test('copyWith replaces only the given texts', () {
      final strings = const GazeStrings().copyWith(copy: 'Kopieren');
      expect(strings.copy, 'Kopieren');
      expect(strings.paste, 'Paste');
    });

    testWidgets('of() returns the defaults without a scope and the scope strings below one', (tester) async {
      late GazeStrings outside;
      late GazeStrings inside;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            outside = GazeStrings.of(context);
            return GazeStringsScope(
              strings: const GazeStrings(paste: 'Einfuegen'),
              child: Builder(
                builder: (context) {
                  inside = GazeStrings.of(context);
                  return const SizedBox();
                },
              ),
            );
          },
        ),
      );
      expect(outside.paste, 'Paste');
      expect(inside.paste, 'Einfuegen');
    });

    testWidgets('a keyboard utility button shows the English default label without a scope', (tester) async {
      await _pumpCopyButton(tester);
      expect(find.text('Copy'), findsOneWidget);
    });

    testWidgets('a keyboard utility button shows the label of the scope', (tester) async {
      await _pumpCopyButton(tester, strings: const GazeStrings(copy: 'Kopieren'));
      expect(find.text('Kopieren'), findsOneWidget);
      expect(find.text('Copy'), findsNothing);
    });

    testWidgets('an explicit label wins over the strings', (tester) async {
      await _pumpCopyButton(
        tester,
        strings: const GazeStrings(copy: 'Kopieren'),
        label: 'Mine',
      );
      expect(find.text('Mine'), findsOneWidget);
    });

    testWidgets('the cursor buttons show the cursor text of the scope unless a label is given', (tester) async {
      GazeKeyboardMoveCursorUpButton up(GazeKeyboardState state, String? label) =>
          GazeKeyboardMoveCursorUpButton(state: state, node: FocusNode(), label: label);
      await _pumpCopyButton(
        tester,
        strings: const GazeStrings(cursor: 'Zeiger'),
        button: up,
      );
      expect(find.text('Zeiger'), findsOneWidget);
      await _pumpCopyButton(
        tester,
        strings: const GazeStrings(cursor: 'Zeiger'),
        label: 'Mine',
        button: up,
      );
      expect(find.text('Mine'), findsOneWidget);
    });

    testWidgets('the date picker header shows the weekdays of the strings', (tester) async {
      final gaze = GazeInteractiveState(settingsStore: GazeInMemorySettingsStore());
      Widget picker() => ProviderScope(
        overrides: [gazeInteractiveProvider.overrideWithValue(gaze)],
        child: MaterialApp(
          home: Scaffold(
            body: GazeDatePicker(initialDate: DateTime(2024, 5, 15), firstDate: DateTime(2020), lastDate: DateTime(2030), route: 'test'),
          ),
        ),
      );
      tester.view.physicalSize = const Size(1600, 1200);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(picker());
      expect(find.text('WED'), findsOneWidget);
      expect(find.text('WEN'), findsNothing);
      expect(find.text('Select'), findsOneWidget);

      await tester.pumpWidget(
        GazeStringsScope(
          strings: const GazeStrings(weekdays: ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'], select: 'Auswaehlen', cancel: 'Abbrechen'),
          child: picker(),
        ),
      );
      expect(find.text('Mi'), findsOneWidget);
      expect(find.text('Auswaehlen'), findsOneWidget);
      expect(find.text('Abbrechen'), findsOneWidget);
    });
  });
}
