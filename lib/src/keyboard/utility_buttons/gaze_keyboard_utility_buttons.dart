//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gaze_strings.dart';
import '../gaze_keyboard_state.dart';
import '../layouts/keyboard_type.enum.dart';
import 'copy.button.dart';
import 'cut.button.dart';
import 'delete_all.button.dart';
import 'delete_word.button.dart';
import 'move_cursor_down.button.dart';
import 'move_cursor_left.button.dart';
import 'move_cursor_right.button.dart';
import 'move_cursor_up.button.dart';
import 'paste.button.dart';
import 'redo.button.dart';
import 'select.button.dart';
import 'undo.button.dart';

/// The row of utility buttons below the text field: undo / redo, select, cursor, copy, paste, cut, delete word and delete all.
class GazeKeyboardUtilityButtons extends ConsumerWidget {
  /// Creates the utility button row of the keyboard [state], every button [keyWidth] wide.
  GazeKeyboardUtilityButtons({super.key, required this.state, required this.node, required this.keyWidth, this.type = KeyboardType.extended});

  /// The keyboard the buttons edit.
  final GazeKeyboardState state;

  /// The focus node of the text field, requested when a button is pressed.
  final FocusNode node;

  /// The keyboard type: only [KeyboardType.editor] shows the cursor up / down buttons.
  final KeyboardType? type;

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
            child: UndoButton(state: state, node: node),
          ),
          SizedBox(
            width: keyWidth,
            child: RedoButton(state: state, node: node),
          ),
        ],
        const Spacer(),
        SizedBox(
          width: keyWidth,
          child: SelectButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: MoveCursorLeftButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: MoveCursorRightButton(state: state, node: node),
        ),
        if (state.onMoveCursorUp != null && state.type == KeyboardType.editor)
          SizedBox(
            width: keyWidth,
            child: MoveCursorUpButton(state: state, node: node),
          ),
        if (state.onMoveCursorDown != null && state.type == KeyboardType.editor)
          SizedBox(
            width: keyWidth,
            child: MoveCursorDownButton(state: state, node: node),
          ),
        SizedBox(
          width: keyWidth,
          child: CopyButton(state: state, node: node, label: selecting ? strings.copy : strings.copyAll),
        ),
        SizedBox(
          width: keyWidth,
          child: PasteButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: CutButton(state: state, node: node, label: selecting ? strings.cut : strings.cutAll),
        ),
        SizedBox(
          width: keyWidth,
          child: DeleteWordButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: DeleteAllButton(controller: state.controller, node: node, route: state.route, state: state),
        ),
      ],
    );
  }
}
