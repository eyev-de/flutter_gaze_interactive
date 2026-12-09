//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../text/gaze_text_edits.extension.dart';
import 'gaze_keyboard_utility_rules.dart';
import 'gaze_keyboard_utility_spec.dart';
import 'gaze_keyboard_utility_spec_button.dart';

/// Copies the selected text, or all text when nothing is being selected.
class GazeKeyboardCopyButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a copy button of the keyboard [state].
  const GazeKeyboardCopyButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: Icons.copy,
    label: (strings) => strings.copy,
    isEnabled: GazeKeyboardUtilityRules.hasTextToEdit,
    onTap: (context, ref, state) => state.controller.copy(),
  );
}
