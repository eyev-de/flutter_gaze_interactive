//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/gaze_platform.dart';
import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../text/text_editing_controller_notifier.dart';
import 'gaze_keyboard_utility_base_button.dart';
import 'gaze_keyboard_utility_button.dart';

/// Undoes the last edit of the `GazeKeyboardState.undoHistoryController`.
class UndoButton extends GazeKeyboardUtilityButton {
  /// Creates an undo button of the keyboard [state].
  UndoButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  /// Whether there is an edit to undo.
  late final undoControllerProvider = NotifierProvider<UndoHistoryControllerNotifier, bool>(
    () => UndoHistoryControllerNotifier(controller: state.undoHistoryController ?? UndoHistoryController()),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = GazeStrings.of(context);
    final theme = GazeTheme.of(context);
    final canUndo = ref.watch(undoControllerProvider);
    final selecting = ref.watch(state.selectingStateProvider);
    final disabled = ref.watch(state.disableStateProvider);
    final enable = selecting == false && canUndo == true && disabled == false;
    return GazeKeyboardUtilityBaseButton(
      text: label ?? strings.undo,
      route: state.route,
      gazeInteractive: enable == true,
      iconColor: enable == true ? theme.onSurface : theme.disabledContent,
      icon: GazePlatform.isApple ? CupertinoIcons.arrow_turn_up_left : Icons.undo,
      textStyle: (textStyle ?? const TextStyle()).copyWith(color: enable == true ? theme.onSurface : theme.disabledContent),
      onTap: enable == true ? () => {node.requestFocus(), state.undoHistoryController?.undo()} : null,
    );
  }
}
