//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../text/gaze_text_cursor.extension.dart';
import 'gaze_keyboard_utility_rules.dart';
import 'gaze_keyboard_utility_spec.dart';
import 'gaze_keyboard_utility_spec_button.dart';

/// Moves the cursor one character to the right.
class GazeKeyboardMoveCursorRightButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a cursor right button of the keyboard [state].
  const GazeKeyboardMoveCursorRightButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: Icons.arrow_forward,
    label: (strings) => strings.cursor,
    isEnabled: GazeKeyboardUtilityRules.hasText,
    reselectable: true,
    onTap: (context, ref, state) {
      state.controller.moveCursorRight(selecting: ref.read(state.selectingStateProvider));
      ref.read(state.selectingWordStateProvider.notifier).set(state.controller.selection.textInside(state.controller.text).isNotEmpty);
    },
  );
}
