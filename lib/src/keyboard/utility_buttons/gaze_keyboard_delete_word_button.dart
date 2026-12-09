//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';

import '../gaze_keyboard_state.dart';
import 'gaze_keyboard_utility_rules.dart';
import 'gaze_keyboard_utility_spec.dart';
import 'gaze_keyboard_utility_spec_button.dart';

/// Deletes the word before the caret.
class GazeKeyboardDeleteWordButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a delete word button of the keyboard [state].
  const GazeKeyboardDeleteWordButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: CupertinoIcons.delete_left_fill,
    label: (strings) => strings.deleteWord,
    isEnabled: GazeKeyboardUtilityRules.hasText,
    destructive: true,
    reselectable: true,
    onTap: (context, ref, state) => _deleteWordBeforeCaret(state),
  );

  static void _deleteWordBeforeCaret(GazeKeyboardState state) {
    final selection = state.controller.selection;
    final textBefore = state.controller.selection.textBefore(state.controller.text);
    // Check if the cursor is next to nothing, at the beginning of the text -> do nothing
    if (textBefore.isEmpty) {
      return;
    }
    // Check if the cursor is next to a space, break or tab -> remove only one character
    if (textBefore[textBefore.length - 1].contains(RegExp(r'\s+'))) {
      var startIndex = selection.base.affinity == TextAffinity.downstream ? selection.baseOffset : selection.extentOffset;
      final endIndex = selection.base.affinity == TextAffinity.upstream ? selection.baseOffset : selection.extentOffset;
      startIndex = selection.baseOffset == state.controller.selection.extentOffset ? startIndex - 1 : startIndex;
      if (startIndex.isNegative) startIndex = 0;
      state.controller
        ..text = state.controller.text.replaceRange(startIndex, endIndex, '')
        ..selection = TextSelection.fromPosition(TextPosition(offset: startIndex));
      return;
    }
    // Identify the word to be deleted -> remove word
    final word = textBefore.trim().split(RegExp(r'\s+')).last;
    state.controller
      ..text = state.controller.text.replaceRange(selection.baseOffset - word.length, selection.baseOffset, '')
      ..selection = TextSelection.fromPosition(TextPosition(offset: selection.baseOffset - word.length));
  }
}
