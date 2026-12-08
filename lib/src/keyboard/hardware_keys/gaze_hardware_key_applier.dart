//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:flutter/services.dart';

import '../gaze_keyboard_state.dart';
import '../keys/gaze_key_type.enum.dart';
import '../layouts/gaze_keyboard_type.enum.dart';
import '../text/gaze_text_edits.extension.dart';
import 'gaze_hardware_cursor.dart';
import 'gaze_hardware_key_action.dart';
import 'gaze_hardware_key_command.dart';

/// Applies [action] to the gaze keyboard [state] through the same edit path the gaze keys use (the
/// [GazeTextEdits] edits, `onKey`, the undo history controller). Returns whether the key was consumed.
///
/// Enter inserts a newline in the editor keyboard only - exactly like the gaze enter key, which does nothing else on
/// the other keyboard types; there the event is not consumed, so an app shortcut can still react to it. Tab inserts a
/// tab in the editor like the gaze tab key and is swallowed elsewhere: a focus traversal would move the focus out of the
/// field and end the hardware typing.
bool applyGazeHardwareKeyAction(GazeKeyboardState state, GazeHardwareKeyAction action) {
  final controller = state.controller;
  final formatters = state.inputFormatters;
  switch (action.command) {
    case GazeHardwareKeyCommand.insertText:
      final text = action.text ?? '';
      state.onKey?.call(data: text, type: GazeKeyType.none);
      controller.insert(text, state.type, formatters, smartPunctuation: false);
      return true;
    case GazeHardwareKeyCommand.backspace:
      state.onKey?.call(data: null, type: GazeKeyType.del);
      controller.backspace(formatters);
      return true;
    case GazeHardwareKeyCommand.deleteForward:
      controller.deleteForward(formatters);
      return true;
    case GazeHardwareKeyCommand.moveLeft:
    case GazeHardwareKeyCommand.moveRight:
    case GazeHardwareKeyCommand.moveLineStart:
    case GazeHardwareKeyCommand.moveLineEnd:
      controller.selection = gazeHardwareMoveSelection(controller.value, action.command, extend: action.extendSelection);
      return true;
    case GazeHardwareKeyCommand.enter:
      if (state.type != GazeKeyboardType.editor) return false;
      state.onKey?.call(data: '\n', type: GazeKeyType.enter);
      controller.insert('\n', state.type, formatters, smartPunctuation: false);
      return true;
    case GazeHardwareKeyCommand.tab:
      if (state.type == GazeKeyboardType.editor) {
        state.onKey?.call(data: '\t', type: GazeKeyType.tab);
        controller.insert('\t', state.type, formatters, smartPunctuation: false);
      }
      return true;
    case GazeHardwareKeyCommand.copy:
      // The gaze copy / cut buttons take the whole text without a selection; a hardware shortcut without one does
      // nothing, like in every other text field (a Ctrl+X must never wipe the text).
      if (controller.selection.isValid && !controller.selection.isCollapsed) controller.copy();
      return true;
    case GazeHardwareKeyCommand.cut:
      if (controller.selection.isValid && !controller.selection.isCollapsed) controller.cut();
      return true;
    case GazeHardwareKeyCommand.paste:
      unawaited(_paste(state));
      return true;
    case GazeHardwareKeyCommand.selectAll:
      controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length);
      return true;
    case GazeHardwareKeyCommand.undo:
      final undo = state.undoHistoryController;
      if (undo == null) return false;
      undo.undo();
      return true;
    case GazeHardwareKeyCommand.redo:
      final undo = state.undoHistoryController;
      if (undo == null) return false;
      undo.redo();
      return true;
  }
}

Future<void> _paste(GazeKeyboardState state) async {
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  final text = data?.text ?? '';
  if (text.isEmpty) return;
  // insert() replaces the selection, keeps the caret valid and runs the input formatters on the result.
  state.controller.insert(text, state.type, state.inputFormatters, smartPunctuation: false);
}
