//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions.dart';
import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../text/text_editing_controller_notifier.dart';
import 'gaze_keyboard_utility_base_button.dart';
import 'gaze_keyboard_utility_button.dart';

/// Toggles the select mode: cursor moves then extend the selection instead of moving the caret.
class SelectButton extends GazeKeyboardUtilityButton {
  /// Creates a select button of the keyboard [state].
  SelectButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  /// Rebuilds the button when the text of the controller changes.
  late final controllerTextProvider = NotifierProvider<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: state.controller),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = GazeStrings.of(context);
    final theme = GazeTheme.of(context);
    final selecting = ref.watch(state.selectingStateProvider);
    final disabled = ref.watch(controllerTextProvider) == '' || ref.watch(state.disableStateProvider);

    // Disable select button if text is empty
    ref.listen(controllerTextProvider, (prev, next) {
      if (next == '' && selecting) ref.read(state.selectingStateProvider.notifier).set(false);
    });

    final enabledColor = selecting ? theme.accent : theme.accent.disabled;
    final backgroundColor = disabled ? theme.accent.disabled : enabledColor;
    return GazeKeyboardUtilityBaseButton(
      text: label ?? strings.select,
      route: state.route,
      icon: MdiIcons.select,
      gazeInteractive: disabled == false,
      iconColor: backgroundColor.onColor(theme: theme, disabled: disabled),
      textStyle: TextStyle(
        color: backgroundColor.onColor(theme: theme, disabled: disabled),
      ),
      backgroundColor: backgroundColor,
      onTap: disabled
          ? null
          : () {
              node.requestFocus();
              // selection to no selection -> move cursor at the end
              if (selecting) {
                state.controller.selection = TextSelection(
                  baseOffset: state.controller.selection.extentOffset,
                  extentOffset: state.controller.selection.extentOffset,
                );
              }
              ref.read(state.selectingStateProvider.notifier).set(!selecting);
              ref.read(state.selectingWordStateProvider.notifier).set(state.controller.selection.textInside(state.controller.text).isNotEmpty);
            },
    );
  }
}
