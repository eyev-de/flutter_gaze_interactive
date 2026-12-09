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

/// Moves the cursor one character to the left.
class GazeKeyboardMoveCursorLeftButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a cursor left button of the keyboard [state].
  const GazeKeyboardMoveCursorLeftButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: Icons.arrow_back,
    label: (strings) => strings.cursor,
    isEnabled: GazeKeyboardUtilityRules.hasText,
    reselectable: true,
    onTap: (context, ref, state) {
      state.controller.moveCursorLeft(selecting: ref.read(state.selectingStateProvider));
      ref.read(state.selectingWordStateProvider.notifier).set(state.controller.selection.textInside(state.controller.text).isNotEmpty);
    },
  );
}
