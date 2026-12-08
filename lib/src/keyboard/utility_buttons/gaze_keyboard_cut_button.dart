//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gaze_strings.dart';
import '../text/gaze_text_edits.extension.dart';
import '../text/text_editing_controller_notifier.dart';
import 'gaze_keyboard_utility_base_button.dart';
import 'gaze_keyboard_utility_button.dart';

/// Cuts the selected text, or all text when nothing is being selected.
class GazeKeyboardCutButton extends GazeKeyboardUtilityButton {
  /// Creates a cut button of the keyboard [state].
  GazeKeyboardCutButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  /// Rebuilds the button when the text of the controller changes.
  late final controllerTextProvider = NotifierProvider<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: state.controller),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = GazeStrings.of(context);
    final selecting = ref.watch(state.selectingStateProvider);
    final wordSelected = ref.watch(state.selectingWordStateProvider);
    final disabled = (selecting && !wordSelected) || ref.watch(controllerTextProvider) == '' || ref.watch(state.disableStateProvider);
    return GazeKeyboardUtilityBaseButton(
      text: label ?? strings.cut,
      state: state,
      icon: Icons.cut,
      route: state.route,
      disabled: disabled,
      textStyle: textStyle,
      onTap: disabled
          ? null
          : () {
              node.requestFocus();
              state.controller.cut();
            },
    );
  }
}
