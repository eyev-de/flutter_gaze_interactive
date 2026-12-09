//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/keyboard/keys/gaze_key_stacked.dart';
import 'package:gaze_interactive/src/keyboard/layouts/german_mobile_layout.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final GazeKeyboardState state = GazeKeyboardState(
    node: FocusNode(),
    route: '/dialog',
    placeholder: 'Search',
    type: GazeKeyboardType.editor,
    controller: TextEditingController(),
    undoHistoryController: UndoHistoryController(),
    selectedKeyboardPlatformType: GazeKeyboardPlatformType.mobile,
  );
  final content = GazeKeyVariants.chars('q', 'Q', '1', '[');
  // The editor layout puts rows 2 and 3 into one row span, so the shift and signs keys are read from the plain three-row extended layout.
  final GazeKeyboardState extendedState = GazeKeyboardState(
    node: FocusNode(),
    route: '/dialog',
    type: GazeKeyboardType.extended,
    controller: TextEditingController(),
    selectedKeyboardPlatformType: GazeKeyboardPlatformType.mobile,
  );
  final contentShift = (germanMobileLayout(extendedState)[1][0] as GazeKey).content as GazeKeyVariants;
  final contentSigns = (germanMobileLayout(extendedState)[2][0] as GazeKey).content as GazeKeyVariants;

  test('On iOS Keyboard when shift key is NOT pressed and signs key is NOT pressed, top left key should return q.', () {
    final key = content.labelFor(shift: false, signs: false);
    expect(key, const GazeKeyText('q'));
  });

  test('On iOS Keyboard when shift key IS pressed and signs key is NOT pressed, top left key should return Q.', () {
    final key = content.labelFor(shift: true, signs: false);
    expect(key, const GazeKeyText('Q'));
  });

  test('On iOS Keyboard when shift key is NOT pressed and signs key IS  pressed, top left key should return 1.', () {
    final key = content.labelFor(shift: false, signs: true);
    expect(key, const GazeKeyText('1'));
  });

  test('On iOS Keyboard when shift key IS  pressed and signs key IS  pressed, top left key should return 1.', () {
    final key = content.labelFor(shift: true, signs: true);
    expect(key, const GazeKeyText('['));
  });

  // Shift

  test('On iOS Keyboard shift key list of icons should be as followed', () {
    expect(contentShift.normal, const GazeKeyIcon(CupertinoIcons.shift));
    expect(contentShift.shift, const GazeKeyIcon(CupertinoIcons.shift_fill));
    expect(contentShift.signs, const GazeKeyText('#+='));
    expect(contentShift.signsShift, const GazeKeyIcon(CupertinoIcons.textformat_123));
  });

  test('On iOS Keyboard when shift key is NOT pressed and signs key is NOT pressed, shift key should be shift.', () {
    final key = contentShift.labelFor(shift: false, signs: false);
    expect(key, const GazeKeyIcon(CupertinoIcons.shift));
  });

  test('On iOS Keyboard when shift key IS pressed and signs key is NOT pressed, shift key should be shift filled.', () {
    final key = contentShift.labelFor(shift: true, signs: false);
    expect(key, const GazeKeyIcon(CupertinoIcons.shift_fill));
  });

  test('On iOS Keyboard when shift key is NOT pressed and signs key IS pressed, shift key should be "#+=".', () {
    final key = contentShift.labelFor(shift: false, signs: true);
    expect(key, const GazeKeyText('#+='));
  });

  test('On iOS Keyboard when shift key IS pressed and signs key IS pressed, shift key should be 123.', () {
    final key = contentShift.labelFor(shift: true, signs: true);
    expect(key, const GazeKeyIcon(CupertinoIcons.textformat_123));
  });

  // signs key

  test('On iOS Keyboard signs key list of icons should be as followed', () {
    expect(
      contentSigns,
      GazeKeyVariants.icons(CupertinoIcons.textformat_123, CupertinoIcons.textformat_123, CupertinoIcons.textformat_abc, CupertinoIcons.textformat_abc),
    );
  });

  test('On iOS Keyboard when shift key is NOT pressed and signs key is NOT pressed, signs key should be 123.', () {
    final key = contentSigns.labelFor(shift: false, signs: false);
    expect(key, const GazeKeyIcon(CupertinoIcons.textformat_123));
  });

  test('On iOS Keyboard when shift key IS pressed and signs key is NOT pressed, signs key should be 123.', () {
    final key = contentSigns.labelFor(shift: true, signs: false);
    expect(key, const GazeKeyIcon(CupertinoIcons.textformat_123));
  });

  test('On iOS Keyboard when shift key is NOT pressed and signs key IS  pressed, signs key should be abc.', () {
    final key = contentSigns.labelFor(shift: false, signs: true);
    expect(key, const GazeKeyIcon(CupertinoIcons.textformat_abc));
  });

  test('On iOS Keyboard when shift key IS  pressed and signs key IS  pressed, signs key should be abc.', () {
    final key = contentSigns.labelFor(shift: true, signs: true);
    expect(key, const GazeKeyIcon(CupertinoIcons.textformat_abc));
  });

  // Stacked keys (e.g. `. ,` / `? !`) draw two characters on top of each other.
  // In auto mode they must use a font budget for two lines and never overflow.

  group('stacked key auto sizing', () {
    const small = BoxConstraints(maxWidth: 50, maxHeight: 55);

    test('budgets a smaller font than a single-content key for the same box', () {
      final stacked = GazeKeyboardKeySizing.optimalStackedFontSize(small);
      final single = GazeKeyboardKeySizing.optimalFontSize(small);
      expect(stacked, lessThan(single), reason: 'two stacked lines must share the key height');
    });

    testWidgets('does not overflow on a small key in auto mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 50,
              height: 55,
              child: GazeKeyStacked(
                bottom: const GazeKeyText('.'),
                top: const GazeKeyText(','),
                backgroundColor: const Color(0xFFACE0D4),
                // Auto resolves a per-box font size; assert no RenderFlex overflow.
                textStyle: TextStyle(fontSize: GazeKeyboardKeySizing.optimalStackedFontSize(small)),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not overflow even at an oversized font (FittedBox safety net)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 40,
              height: 40,
              child: GazeKeyStacked(
                bottom: const GazeKeyText('?'),
                top: const GazeKeyText('!'),
                backgroundColor: const Color(0xFFACE0D4),
                // Deliberately far larger than the box would allow for two lines.
                textStyle: const TextStyle(fontSize: 60),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
