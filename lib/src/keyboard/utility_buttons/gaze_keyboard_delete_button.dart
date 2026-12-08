//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../keys/gaze_key_type.enum.dart';
import '../text/gaze_text_graphemes.extension.dart';
import '../text/text_editing_controller_notifier.dart';
import 'gaze_keyboard_utility_base_button.dart';
import 'gaze_keyboard_utility_button.dart';

/// Deletes the selection, or the character before the caret (one grapheme).
class GazeKeyboardDeleteButton extends GazeKeyboardUtilityButton {
  /// Creates a delete character button of the keyboard [state].
  GazeKeyboardDeleteButton({super.key, required super.state, required super.node, super.label = 'Character'});

  /// Rebuilds the button when the text of the controller changes.
  late final controllerProvider = NotifierProvider<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: state.controller),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = GazeStrings.of(context);
    final theme = GazeTheme.of(context);
    final selecting = ref.watch(state.selectingStateProvider);
    final wordSelected = ref.watch(state.selectingWordStateProvider);
    final disabled = (selecting && !wordSelected) || (ref.watch(controllerProvider) == '' || ref.watch(state.disableStateProvider));
    return GazeKeyboardUtilityBaseButton(
      text: label ?? strings.deleteCharacter,
      backgroundColor: theme.destructive,
      state: state,
      disabled: disabled,
      icon: CupertinoIcons.delete_left,
      route: state.route,
      reselectable: true,
      onTap: disabled
          ? () => state.onKey?.call(data: '', type: GazeKeyType.del)
          : () {
              node.requestFocus();
              // If select mode is activated but no text is selected -> nothing is deleted
              if (selecting && state.controller.selection.textInside(state.controller.text).isEmpty) {
                return null;
              }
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
            },
    );
  }
}
