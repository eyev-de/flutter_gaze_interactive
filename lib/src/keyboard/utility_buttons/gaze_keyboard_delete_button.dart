//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../gaze_keyboard_state.dart';
import '../keys/gaze_key_type.enum.dart';
import '../text/gaze_text_graphemes.extension.dart';
import 'gaze_keyboard_utility_rules.dart';
import 'gaze_keyboard_utility_spec.dart';
import 'gaze_keyboard_utility_spec_button.dart';

/// Deletes the selection, or the character before the caret (one grapheme).
class GazeKeyboardDeleteButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a delete character button of the keyboard [state].
  const GazeKeyboardDeleteButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: CupertinoIcons.delete_left,
    label: (strings) => strings.deleteCharacter,
    isEnabled: GazeKeyboardUtilityRules.hasTextToEdit,
    destructive: true,
    reselectable: true,
    onTap: (context, ref, state) => _deleteBeforeCaret(ref, state),
    onDisabledTap: (context, ref, state) => state.onKey?.call(data: '', type: GazeKeyType.del),
  );

  static void _deleteBeforeCaret(WidgetRef ref, GazeKeyboardState state) {
    // If select mode is activated but no text is selected -> nothing is deleted
    if (ref.read(state.selectingStateProvider) && state.controller.selection.textInside(state.controller.text).isEmpty) return;
    final selection = state.controller.selection;
    String deletedText = '';
    if (state.controller.text.isNotEmpty) {
      var startIndex = selection.base.affinity == TextAffinity.downstream ? selection.baseOffset : selection.extentOffset;
      final endIndex = selection.base.affinity == TextAffinity.upstream ? selection.baseOffset : selection.extentOffset;
      // One grapheme cluster back, not one code unit: an emoji is a surrogate pair, and `startIndex - 1` left half of
      // it standing as a broken glyph that took a second press to go (user report 2026-09-14). This button has its
      // own delete path (it reports the deleted text through onKey), so it needs the same care backspace() takes.
      startIndex = selection.baseOffset == selection.extentOffset ? state.controller.graphemeBefore(startIndex) : startIndex;
      if (startIndex.isNegative) startIndex = 0;
      deletedText = state.controller.text.substring(startIndex, endIndex);
      state.controller
        ..text = state.controller.text.replaceRange(startIndex, endIndex, '')
        ..selection = TextSelection.fromPosition(TextPosition(offset: startIndex));
    }
    ref.read(state.selectingWordStateProvider.notifier).set(state.controller.selection.textInside(state.controller.text).isNotEmpty);
    state.onKey?.call(data: deletedText, type: GazeKeyType.del);
  }
}
