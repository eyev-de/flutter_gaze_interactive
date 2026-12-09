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

/// Pastes the clipboard text at the caret, replacing the selection.
class GazeKeyboardPasteButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a paste button of the keyboard [state].
  const GazeKeyboardPasteButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: Icons.paste,
    label: (strings) => strings.paste,
    isEnabled: GazeKeyboardUtilityRules.hasClipboardText,
    onTap: (context, ref, state) async {
      await state.controller.paste(state.inputFormatters, selecting: ref.read(state.selectingStateProvider));
      ref.read(state.selectingStateProvider.notifier).set(false);
      ref.read(state.selectingWordStateProvider.notifier).set(false);
    },
  );
}
