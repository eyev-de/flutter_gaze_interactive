//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants.dart';
import '../../../core/extensions.dart';
import '../../../core/text_editing_controller_notifier.dart';
import '../keyboard_utility_buttons.dart';

class SelectButton extends GazeKeyboardUtilityButton {
  SelectButton({super.key, required super.state, required super.node, super.label = 'Select', super.textStyle});

  late final controllerTextProvider = NotifierProvider<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: state.controller),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selecting = ref.watch(state.selectingStateProvider);
    final disabled = ref.watch(controllerTextProvider) == '' || ref.watch(state.disableStateProvider);

    // Disable select button if text is empty
    ref.listen(controllerTextProvider, (prev, next) {
      if (next == '' && selecting) ref.read(state.selectingStateProvider.notifier).set(false);
    });

    final enabledColor = selecting ? tealColor : tealColor.disabled;
    final backgroundColor = disabled ? tealColor.disabled : enabledColor;
    return GazeKeyboardUtilityBaseButton(
      text: label,
      route: state.route,
      icon: MdiIcons.select,
      gazeInteractive: disabled == false,
      iconColor: backgroundColor.onColor(disabled: disabled),
      textStyle: TextStyle(color: backgroundColor.onColor(disabled: disabled)),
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
