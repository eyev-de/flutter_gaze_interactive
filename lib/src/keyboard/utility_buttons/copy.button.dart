//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../text/text_editing_controller_notifier.dart';
import '../text/text_edits.extension.dart';
import 'gaze_keyboard_utility_base_button.dart';
import 'gaze_keyboard_utility_button.dart';

/// Copies the selected text, or all text when nothing is being selected.
class CopyButton extends GazeKeyboardUtilityButton {
  /// Creates a copy button of the keyboard [state].
  CopyButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  /// Rebuilds the button when the text of the controller changes.
  late final controllerTextProvider = NotifierProvider<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: state.controller),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = GazeStrings.of(context);
    final theme = GazeTheme.of(context);
    final selecting = ref.watch(state.selectingStateProvider);
    final wordSelected = ref.watch(state.selectingWordStateProvider);
    final disabled = (selecting && !wordSelected) || ref.watch(controllerTextProvider) == '' || ref.watch(state.disableStateProvider);
    return GazeKeyboardUtilityBaseButton(
      text: label ?? strings.copy,
      state: state,
      icon: Icons.copy,
      route: state.route,
      gazeInteractive: disabled == false,
      iconColor: disabled ? theme.disabledContent : null,
      textStyle: (textStyle ?? const TextStyle()).copyWith(color: disabled ? theme.disabledContent : null),
      onTap: disabled
          ? null
          : () {
              node.requestFocus();
              state.controller.copy();
            },
    );
  }
}
