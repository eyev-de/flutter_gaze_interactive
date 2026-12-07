//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../text/clipboard_provider.dart';
import '../text/text_edits.extension.dart';
import 'gaze_keyboard_utility_base_button.dart';
import 'gaze_keyboard_utility_button.dart';

/// Pastes the clipboard text at the caret, replacing the selection.
class PasteButton extends GazeKeyboardUtilityButton {
  /// Creates a paste button of the keyboard [state].
  const PasteButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = GazeStrings.of(context);
    final theme = GazeTheme.of(context);
    final selecting = ref.watch(state.selectingStateProvider);
    final clipboardContent = ref.watch(clipboardTextProvider);
    final disabled = ref.watch(state.disableStateProvider);
    return GazeKeyboardUtilityBaseButton(
      text: label ?? strings.paste,
      state: state,
      icon: Icons.paste,
      route: state.route,
      gazeInteractive: clipboardContent != '' && disabled == false,
      iconColor: clipboardContent != '' && !disabled ? null : theme.disabledContent,
      textStyle: (textStyle ?? const TextStyle()).copyWith(color: clipboardContent != '' && disabled == false ? null : theme.disabledContent),
      onTap: clipboardContent != '' && !disabled
          ? () async {
              node.requestFocus();
              await state.controller.paste(state.inputFormatters, selecting: selecting);
              ref.read(state.selectingStateProvider.notifier).set(false);
              ref.read(state.selectingWordStateProvider.notifier).set(false);
            }
          : null,
    );
  }
}
