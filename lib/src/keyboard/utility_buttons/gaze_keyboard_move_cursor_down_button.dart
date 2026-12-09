//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import 'gaze_keyboard_utility_rules.dart';
import 'gaze_keyboard_utility_spec.dart';
import 'gaze_keyboard_utility_spec_button.dart';

/// Moves the cursor one line down through `GazeKeyboardState.onMoveCursorDown`.
class GazeKeyboardMoveCursorDownButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a cursor down button of the keyboard [state].
  const GazeKeyboardMoveCursorDownButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: Icons.arrow_downward,
    label: (strings) => strings.cursor,
    isEnabled: GazeKeyboardUtilityRules.hasText,
    reselectable: true,
    onTap: (context, ref, state) => state.onMoveCursorDown?.call(selecting: ref.read(state.selectingStateProvider)),
  );
}
