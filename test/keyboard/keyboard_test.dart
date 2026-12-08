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
import 'package:gaze_interactive/src/keyboard/keys/gaze_key_variant.dart';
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
  const List<String> content = ['q', 'Q', '1', '['];
  // The editor layout puts rows 2 and 3 into one row span, so the shift and signs keys are read from the plain three-row extended layout.
  final GazeKeyboardState extendedState = GazeKeyboardState(
    node: FocusNode(),
    route: '/dialog',
    type: GazeKeyboardType.extended,
    controller: TextEditingController(),
    selectedKeyboardPlatformType: GazeKeyboardPlatformType.mobile,
  );
  final List<dynamic> contentShift = (germanMobileLayout(extendedState)[1][0] as GazeKey).content as List<dynamic>;
  final List<dynamic> contentSigns = (germanMobileLayout(extendedState)[2][0] as GazeKey).content as List<dynamic>;

  test('On iOS Keyboard when shift key is NOT pressed and signs key is NOT pressed, top left key should return q.', () {
    final String key = gazeKeyVariant(list: content, signs: false, shift: false) as String;
    expect(key, 'q');
  });

  test('On iOS Keyboard when shift key IS pressed and signs key is NOT pressed, top left key should return Q.', () {
    final String key = gazeKeyVariant(list: content, signs: false, shift: true) as String;
    expect(key, 'Q');
  });

  test('On iOS Keyboard when shift key is NOT pressed and signs key IS  pressed, top left key should return 1.', () {
    final String key = gazeKeyVariant(list: content, signs: true, shift: false) as String;
    expect(key, '1');
  });

  test('On iOS Keyboard when shift key IS  pressed and signs key IS  pressed, top left key should return 1.', () {
    final String key = gazeKeyVariant(list: content, signs: true, shift: true) as String;
    expect(key, '[');
  });

  // Shift

  test('On iOS Keyboard shift key list of icons should be as followed', () {
    expect(contentShift, [CupertinoIcons.shift, CupertinoIcons.shift_fill, '#+=', CupertinoIcons.textformat_123]);
  });

  test('On iOS Keyboard when shift key is NOT pressed and signs key is NOT pressed, shift key should be shift.', () {
    final IconData key = gazeKeyVariant(list: contentShift, signs: false, shift: false) as IconData;
    expect(key, CupertinoIcons.shift);
  });

  test('On iOS Keyboard when shift key IS pressed and signs key is NOT pressed, shift key should be shift filled.', () {
    final IconData key = gazeKeyVariant(list: contentShift, signs: false, shift: true) as IconData;
    expect(key, CupertinoIcons.shift_fill);
  });

  test('On iOS Keyboard when shift key is NOT pressed and signs key IS pressed, shift key should be "#+=".', () {
    final String key = gazeKeyVariant(list: contentShift, signs: true, shift: false) as String;
    expect(key, '#+=');
  });

  test('On iOS Keyboard when shift key IS pressed and signs key IS pressed, shift key should be 123.', () {
    final IconData key = gazeKeyVariant(list: contentShift, signs: true, shift: true) as IconData;
    expect(key, CupertinoIcons.textformat_123);
  });

  // signs key

  test('On iOS Keyboard signs key list of icons should be as followed', () {
    expect(contentSigns, [CupertinoIcons.textformat_123, CupertinoIcons.textformat_123, CupertinoIcons.textformat_abc, CupertinoIcons.textformat_abc]);
  });

  test('On iOS Keyboard when shift key is NOT pressed and signs key is NOT pressed, signs key should be 123.', () {
    final IconData key = gazeKeyVariant(list: contentSigns, signs: false, shift: false) as IconData;
    expect(key, CupertinoIcons.textformat_123);
  });

  test('On iOS Keyboard when shift key IS pressed and signs key is NOT pressed, signs key should be 123.', () {
    final IconData key = gazeKeyVariant(list: contentSigns, signs: false, shift: true) as IconData;
    expect(key, CupertinoIcons.textformat_123);
  });

  test('On iOS Keyboard when shift key is NOT pressed and signs key IS  pressed, signs key should be abc.', () {
    final IconData key = gazeKeyVariant(list: contentSigns, signs: true, shift: false) as IconData;
    expect(key, CupertinoIcons.textformat_abc);
  });

  test('On iOS Keyboard when shift key IS  pressed and signs key IS  pressed, signs key should be abc.', () {
    final IconData key = gazeKeyVariant(list: contentSigns, signs: true, shift: true) as IconData;
    expect(key, CupertinoIcons.textformat_abc);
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
              child: KeyboardKeyStackedString(
                characters: const ['.', ','],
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
              child: KeyboardKeyStackedString(
                characters: const ['?', '!'],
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
