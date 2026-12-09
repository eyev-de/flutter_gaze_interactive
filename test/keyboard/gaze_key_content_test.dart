//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/keyboard/keys/gaze_key_press.dart';

GazeKeyLabel _pick(GazeKeyContent content, {bool shift = false, bool signs = false}) => content.labelFor(shift: shift, signs: signs);

void main() {
  group('GazeKeyVariants.labelFor', () {
    final q = GazeKeyVariants.chars('q', 'Q', '1', '[');

    test('picks the label of each layer', () {
      expect(_pick(q), const GazeKeyText('q'));
      expect(_pick(q, shift: true), const GazeKeyText('Q'));
      expect(_pick(q, signs: true), const GazeKeyText('1'));
      expect(_pick(q, shift: true, signs: true), const GazeKeyText('['));
    });

    test('a key without signs labels keeps its normal and shifted label in the signs layer', () {
      final comma = GazeKeyVariants.chars(',', '<');
      expect(_pick(comma, signs: true), const GazeKeyText(','));
      expect(_pick(comma, shift: true, signs: true), const GazeKeyText('<'));
    });

    test('mixes icon and text labels', () {
      const shiftKey = GazeKeyVariants(
        normal: GazeKeyIcon(Icons.arrow_upward),
        shift: GazeKeyIcon(Icons.arrow_circle_up),
        signs: GazeKeyText('#+='),
        signsShift: GazeKeyIcon(Icons.numbers),
      );
      expect(_pick(shiftKey), const GazeKeyIcon(Icons.arrow_upward));
      expect(_pick(shiftKey, shift: true), const GazeKeyIcon(Icons.arrow_circle_up));
      expect(_pick(shiftKey, signs: true), const GazeKeyText('#+='));
      expect(_pick(shiftKey, shift: true, signs: true), const GazeKeyIcon(Icons.numbers));
    });

    test('icons builds icon variants', () {
      expect(_pick(GazeKeyVariants.icons(Icons.add, Icons.remove), shift: true), const GazeKeyIcon(Icons.remove));
    });

    test('a single label is the same in every state', () {
      const a = GazeKeyText('a');
      expect(_pick(a, shift: true, signs: true), a);
    });
  });

  group('isBlankFor', () {
    test('an empty text and nothing else is blank', () {
      expect(const GazeKeyText('').isBlank, isTrue);
      expect(GazeKeyLabel.blank.isBlank, isTrue);
      expect(const GazeKeyText(' ').isBlank, isFalse);
      expect(const GazeKeyIcon(Icons.add).isBlank, isFalse);
    });

    test('a variant key is blank exactly in the layers with a blank label', () {
      final z = GazeKeyVariants.chars('z', 'Z', '', '');
      expect(z.isBlankFor(shift: false, signs: false), isFalse);
      expect(z.isBlankFor(shift: true, signs: false), isFalse);
      expect(z.isBlankFor(shift: false, signs: true), isTrue);
      expect(z.isBlankFor(shift: true, signs: true), isTrue);
    });

    test('a single label is blank when it is empty', () {
      expect(const GazeKeyText('').isBlankFor(shift: false, signs: false), isTrue);
      expect(const GazeKeyText('a').isBlankFor(shift: true, signs: true), isFalse);
    });

    test('a stacked key is never blank outside the signs layer', () {
      final stacked = GazeKeyVariants.stackedChars('@', '.', '', '');
      expect(stacked.stacked, isTrue);
      expect(stacked.isBlankFor(shift: false, signs: false), isFalse);
      expect(stacked.isBlankFor(shift: true, signs: false), isFalse);
      expect(stacked.isBlankFor(shift: false, signs: true), isTrue);
    });
  });

  group('gazeKeyPressedText', () {
    String? pressed(GazeKeyContent content, {GazeKeyType type = GazeKeyType.none, bool shift = false, bool signs = false}) =>
        gazeKeyPressedText(content: content, type: type, shift: shift, signs: signs);

    test('variants insert the text of the shown layer', () {
      final q = GazeKeyVariants.chars('q', 'Q', '1', '[');
      expect(pressed(q), 'q');
      expect(pressed(q, shift: true), 'Q');
      expect(pressed(q, signs: true), '1');
      expect(pressed(q, shift: true, signs: true), '[');
    });

    test('variants of keys that only change the keyboard state insert nothing', () {
      final key = GazeKeyVariants.chars('a', 'b');
      for (final type in [GazeKeyType.shift, GazeKeyType.caps, GazeKeyType.signs, GazeKeyType.close]) {
        expect(pressed(key, type: type), isNull, reason: '$type');
      }
    });

    test('an icon or blank variant inserts nothing', () {
      expect(pressed(GazeKeyVariants.icons(Icons.add, Icons.remove)), isNull);
      expect(pressed(GazeKeyVariants.chars('z', 'Z', '', ''), signs: true), isNull);
    });

    test('a single letter is upper case while shift is active, other text is kept', () {
      expect(pressed(const GazeKeyText('q'), shift: true), 'Q');
      expect(pressed(const GazeKeyText('ä'), shift: true), 'Ä');
      expect(pressed(const GazeKeyText('q')), 'q');
      expect(pressed(const GazeKeyText(' '), shift: true), ' ');
      expect(pressed(const GazeKeyText('ctrl'), type: GazeKeyType.ctrl, shift: true), 'ctrl');
    });

    test('the space bar icon inserts a space, other icons nothing', () {
      expect(pressed(const GazeKeyIcon(Icons.space_bar)), ' ');
      expect(pressed(const GazeKeyIcon(Icons.keyboard_hide)), isNull);
    });
  });

  group('rendering', () {
    final state = GazeKeyboardState(controller: TextEditingController(), route: 'test', selectedKeyboardPlatformType: GazeKeyboardPlatformType.desktop);

    Future<ProviderContainer> pump(WidgetTester tester, GazeKeyContent content) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: GazeInMemorySettingsStore()))],
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 100,
                  height: 100,
                  child: Row(
                    children: [GazeKey(content: content, keyboardState: state)],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return ProviderScope.containerOf(tester.element(find.byType(GazeKey)));
    }

    testWidgets('a stacked key draws both texts and only the top one with shift', (tester) async {
      final container = await pump(tester, GazeKeyVariants.stackedChars('.', ','));
      expect(find.text('.'), findsOneWidget);
      expect(find.text(','), findsOneWidget);

      container.read(state.shiftStateProvider.notifier).set(true);
      await tester.pump();
      expect(find.text('.'), findsNothing);
      expect(find.text(','), findsOneWidget);
    });

    testWidgets('a stacked mobile key shows its signs label alone in the signs layer', (tester) async {
      final container = await pump(tester, GazeKeyVariants.stackedChars('@', '.', '"', '*'));
      expect(find.text('@'), findsOneWidget);
      expect(find.text('.'), findsOneWidget);

      container.read(state.signsStateProvider.notifier).set(true);
      await tester.pump();
      expect(find.text('"'), findsOneWidget);
      expect(find.text('@'), findsNothing);
    });

    testWidgets('variants follow shift and signs; a blank layer turns the key into a spacer', (tester) async {
      final container = await pump(tester, GazeKeyVariants.chars('z', 'Z', '', ''));
      expect(find.text('z'), findsOneWidget);

      container.read(state.shiftStateProvider.notifier).set(true);
      await tester.pump();
      expect(find.text('Z'), findsOneWidget);

      container.read(state.signsStateProvider.notifier).set(true);
      await tester.pump();
      expect(find.byType(GazeButton), findsNothing);
      expect(find.byType(Spacer), findsOneWidget);
    });

    testWidgets('a single letter shows upper case with shift', (tester) async {
      final container = await pump(tester, const GazeKeyText('q'));
      expect(find.text('q'), findsOneWidget);
      container.read(state.shiftStateProvider.notifier).set(true);
      await tester.pump();
      expect(find.text('Q'), findsOneWidget);
    });

    testWidgets('icon variants show the icon of the layer', (tester) async {
      final container = await pump(tester, GazeKeyVariants.icons(Icons.add, Icons.remove));
      expect(find.byIcon(Icons.add), findsOneWidget);
      container.read(state.shiftStateProvider.notifier).set(true);
      await tester.pump();
      expect(find.byIcon(Icons.remove), findsOneWidget);
    });
  });
}
