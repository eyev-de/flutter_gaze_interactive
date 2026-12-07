//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions.dart';
import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../text/text_editing_controller_notifier.dart';
import 'gaze_keyboard_utility_base_button.dart';
import 'gaze_keyboard_utility_button.dart';

/// Deletes the word before the caret.
class DeleteWordButton extends GazeKeyboardUtilityButton {
  /// Creates a delete word button of the keyboard [state].
  DeleteWordButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  /// Rebuilds the button when the text of the controller changes.
  late final controllerTextProvider = NotifierProvider<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: state.controller),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = GazeStrings.of(context);
    final theme = GazeTheme.of(context);
    final disabled = ref.watch(controllerTextProvider) == '' || ref.watch(state.disableStateProvider);
    return GazeKeyboardUtilityBaseButton(
      text: label ?? strings.deleteWord,
      reselectable: true,
      route: state.route,
      gazeInteractive: disabled == false,
      icon: CupertinoIcons.delete_left_fill,
      backgroundColor: disabled ? theme.accent.disabled : theme.destructive.background,
      textStyle: TextStyle(color: disabled ? theme.disabledContent : theme.onDestructive),
      iconColor: disabled ? theme.disabledContent : theme.onDestructive,
      onTap: disabled
          ? null
          : () {
              node.requestFocus();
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
            },
    );
  }
}
