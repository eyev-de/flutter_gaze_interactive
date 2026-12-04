//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants.dart';
import '../../../core/extensions.dart';
import '../../../core/text_editing_controller_notifier.dart';
import '../keyboard_utility_buttons.dart';

class CopyButton extends GazeKeyboardUtilityButton {
  CopyButton({super.key, required super.state, required super.node, super.label = 'Copy', super.textStyle});

  late final controllerTextProvider = NotifierProvider<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: state.controller),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selecting = ref.watch(state.selectingStateProvider);
    final wordSelected = ref.watch(state.selectingWordStateProvider);
    final disabled = (selecting && !wordSelected) || ref.watch(controllerTextProvider) == '' || ref.watch(state.disableStateProvider);
    return GazeKeyboardUtilityBaseButton(
      text: label,
      state: state,
      icon: Icons.copy,
      route: state.route,
      gazeInteractive: disabled == false,
      iconColor: disabled ? textDisabledColor : null,
      textStyle: (textStyle ?? const TextStyle()).copyWith(color: disabled ? textDisabledColor : null),
      onTap: disabled
          ? null
          : () {
              node.requestFocus();
              state.controller.copy();
            },
    );
  }
}
