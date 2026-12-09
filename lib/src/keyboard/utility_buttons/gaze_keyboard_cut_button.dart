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

/// Cuts the selected text, or all text when nothing is being selected.
class GazeKeyboardCutButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a cut button of the keyboard [state].
  const GazeKeyboardCutButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: Icons.cut,
    label: (strings) => strings.cut,
    isEnabled: GazeKeyboardUtilityRules.hasTextToEdit,
    onTap: (context, ref, state) => state.controller.cut(),
  );
}
