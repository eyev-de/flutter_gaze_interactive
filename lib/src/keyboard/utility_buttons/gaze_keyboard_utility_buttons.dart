//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gaze_strings.dart';
import '../gaze_keyboard_state.dart';
import '../layouts/gaze_keyboard_type.enum.dart';
import 'gaze_keyboard_copy_button.dart';
import 'gaze_keyboard_cut_button.dart';
import 'gaze_keyboard_delete_all_button.dart';
import 'gaze_keyboard_delete_word_button.dart';
import 'gaze_keyboard_move_cursor_down_button.dart';
import 'gaze_keyboard_move_cursor_left_button.dart';
import 'gaze_keyboard_move_cursor_right_button.dart';
import 'gaze_keyboard_move_cursor_up_button.dart';
import 'gaze_keyboard_paste_button.dart';
import 'gaze_keyboard_redo_button.dart';
import 'gaze_keyboard_select_button.dart';
import 'gaze_keyboard_undo_button.dart';

/// The row of utility buttons below the text field: undo / redo, select, cursor, copy, paste, cut, delete word and delete all.
class GazeKeyboardUtilityButtons extends ConsumerWidget {
  /// Creates the utility button row of the keyboard [state], every button [keyWidth] wide.
  GazeKeyboardUtilityButtons({super.key, required this.state, required this.node, required this.keyWidth, this.type = GazeKeyboardType.extended});

  /// The keyboard the buttons edit.
  final GazeKeyboardState state;

  /// The focus node of the text field, requested when a button is pressed.
  final FocusNode node;

  /// The keyboard type: only [GazeKeyboardType.editor] shows the cursor up / down buttons.
  final GazeKeyboardType? type;

  /// Width of one key of the keys grid below - every utility button is exactly one key wide.
  final double keyWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selecting = ref.watch(state.selectingStateProvider);
    final strings = GazeStrings.of(context);
    // Undo/redo below the two-key submit button, a flexible gap, the select/cursor/copy/paste/cut group below the
    // text field, an empty key below the delete char button and delete all below the delete word button. Every button
    // is exactly one keyboard key wide and the row spans the full screen width, aligning with the keys grid below.
    return Row(
      children: [
        if (state.undoHistoryController != null) ...[
          SizedBox(
            width: keyWidth,
            child: GazeKeyboardUndoButton(state: state, node: node),
          ),
          SizedBox(
            width: keyWidth,
            child: GazeKeyboardRedoButton(state: state, node: node),
          ),
        ],
        const Spacer(),
        SizedBox(
          width: keyWidth,
          child: GazeKeyboardSelectButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: GazeKeyboardMoveCursorLeftButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: GazeKeyboardMoveCursorRightButton(state: state, node: node),
        ),
        if (state.onMoveCursorUp != null && state.type == GazeKeyboardType.editor)
          SizedBox(
            width: keyWidth,
            child: GazeKeyboardMoveCursorUpButton(state: state, node: node),
          ),
        if (state.onMoveCursorDown != null && state.type == GazeKeyboardType.editor)
          SizedBox(
            width: keyWidth,
            child: GazeKeyboardMoveCursorDownButton(state: state, node: node),
          ),
        SizedBox(
          width: keyWidth,
          child: GazeKeyboardCopyButton(state: state, node: node, label: selecting ? strings.copy : strings.copyAll),
        ),
        SizedBox(
          width: keyWidth,
          child: GazeKeyboardPasteButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: GazeKeyboardCutButton(state: state, node: node, label: selecting ? strings.cut : strings.cutAll),
        ),
        SizedBox(
          width: keyWidth,
          child: GazeKeyboardDeleteWordButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: GazeKeyboardDeleteAllButton(controller: state.controller, node: node, route: state.route, state: state),
        ),
      ],
    );
  }
}
