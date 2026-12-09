//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'gaze_keyboard_utility_rules.dart';
import 'gaze_keyboard_utility_spec.dart';
import 'gaze_keyboard_utility_spec_button.dart';

/// Toggles the select mode: cursor moves then extend the selection instead of moving the caret.
class GazeKeyboardSelectButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a select button of the keyboard [state].
  const GazeKeyboardSelectButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: MdiIcons.select,
    label: (strings) => strings.select,
    isEnabled: GazeKeyboardUtilityRules.hasText,
    isActive: (ref, state) => ref.watch(state.selectingStateProvider),
    onTap: (context, ref, state) {
      final selecting = ref.read(state.selectingStateProvider);
      // selection to no selection -> move cursor at the end
      if (selecting) {
        state.controller.selection = TextSelection(baseOffset: state.controller.selection.extentOffset, extentOffset: state.controller.selection.extentOffset);
      }
      ref.read(state.selectingStateProvider.notifier).set(!selecting);
      ref.read(state.selectingWordStateProvider.notifier).set(state.controller.selection.textInside(state.controller.text).isNotEmpty);
    },
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The select mode ends with the text: there is nothing left to select.
    ref.listen(state.controllerTextProvider, (previous, next) {
      if (next.isEmpty && ref.read(state.selectingStateProvider)) ref.read(state.selectingStateProvider.notifier).set(false);
    });
    return super.build(context, ref);
  }
}
