//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/gaze_platform.dart';
import 'gaze_keyboard_utility_rules.dart';
import 'gaze_keyboard_utility_spec.dart';
import 'gaze_keyboard_utility_spec_button.dart';

/// Redoes the last undone edit of the `GazeKeyboardState.undoHistoryController`.
class GazeKeyboardRedoButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a redo button of the keyboard [state].
  const GazeKeyboardRedoButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: GazePlatform.isApple ? CupertinoIcons.arrow_turn_up_right : Icons.redo,
    label: (strings) => strings.redo,
    isEnabled: GazeKeyboardUtilityRules.canRedo,
    onTap: (context, ref, state) => state.undoHistoryController?.redo(),
  );
}
