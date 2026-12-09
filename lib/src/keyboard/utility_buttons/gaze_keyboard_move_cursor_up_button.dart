//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import 'gaze_keyboard_utility_rules.dart';
import 'gaze_keyboard_utility_spec.dart';
import 'gaze_keyboard_utility_spec_button.dart';

/// Moves the cursor one line up through `GazeKeyboardState.onMoveCursorUp`.
class GazeKeyboardMoveCursorUpButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a cursor up button of the keyboard [state].
  const GazeKeyboardMoveCursorUpButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: Icons.arrow_upward,
    label: (strings) => strings.cursor,
    isEnabled: GazeKeyboardUtilityRules.hasText,
    reselectable: true,
    onTap: (context, ref, state) => state.onMoveCursorUp?.call(selecting: ref.read(state.selectingStateProvider)),
  );
}
