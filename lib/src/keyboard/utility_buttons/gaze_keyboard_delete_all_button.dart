//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/gaze_platform.dart';
import '../../gaze_interactive_provider.dart';
import 'gaze_keyboard_delete_all_dialog.dart';
import 'gaze_keyboard_utility_rules.dart';
import 'gaze_keyboard_utility_spec.dart';
import 'gaze_keyboard_utility_spec_button.dart';

/// Clears the whole text of the keyboard after a confirmation dialog; it stays enabled while the keyboard is disabled, so dictation can be cleared.
class GazeKeyboardDeleteAllButton extends GazeKeyboardUtilitySpecButton {
  /// Creates a delete all button of the keyboard [state].
  const GazeKeyboardDeleteAllButton({
    super.key,
    required super.state,
    required super.node,
    super.label,
    super.textStyle,
    this.dialogTitle,
    this.dialogText,
    this.dialogCancelText,
    this.dialogConfirmText,
  });

  /// Texts of the confirmation dialog; `null` = the `GazeStrings` of the context.
  final String? dialogTitle;

  /// Message of the dialog.
  final String? dialogText;

  /// Text of the cancel button.
  final String? dialogCancelText;

  /// Text of the confirm button.
  final String? dialogConfirmText;

  @override
  GazeKeyboardUtilitySpec get spec => GazeKeyboardUtilitySpec(
    icon: GazePlatform.isApple ? CupertinoIcons.delete : Icons.delete,
    label: (strings) => strings.deleteAll,
    isEnabled: GazeKeyboardUtilityRules.hasText,
    destructive: true,
    ignoresDisabledKeyboard: true,
    onTap: (context, ref, state) => showGazeKeyboardDeleteAllDialog(
      context,
      gazeInteractive: ref.read(gazeInteractiveProvider),
      controller: state.controller,
      route: state.route,
      title: dialogTitle,
      text: dialogText,
      cancelText: dialogCancelText,
      confirmText: dialogConfirmText,
    ),
  );
}
