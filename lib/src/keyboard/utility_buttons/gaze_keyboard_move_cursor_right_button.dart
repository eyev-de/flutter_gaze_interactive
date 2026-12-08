//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gaze_strings.dart';
import '../text/gaze_text_cursor.extension.dart';
import '../text/text_editing_controller_notifier.dart';
import 'gaze_keyboard_utility_base_button.dart';
import 'gaze_keyboard_utility_button.dart';

/// Moves the cursor one character to the right.
class GazeKeyboardMoveCursorRightButton extends GazeKeyboardUtilityButton {
  /// Creates a cursor right button of the keyboard [state].
  GazeKeyboardMoveCursorRightButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  /// Rebuilds the button when the text of the controller changes.
  late final controllerTextProvider = NotifierProvider<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: state.controller),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = GazeStrings.of(context);
    final selecting = ref.watch(state.selectingStateProvider);
    final disabled = ref.watch(controllerTextProvider) == '' || ref.watch(state.disableStateProvider);
    return GazeKeyboardUtilityBaseButton(
      text: label ?? strings.cursor,
      route: state.route,
      state: state,
      reselectable: true,
      icon: Icons.arrow_forward,
      disabled: disabled,
      textStyle: textStyle,
      onTap: disabled
          ? null
          : () {
              node.requestFocus();
              state.controller.moveCursorRight(selecting: selecting);
              ref.read(state.selectingWordStateProvider.notifier).set(state.controller.selection.textInside(state.controller.text).isNotEmpty);
            },
    );
  }
}
