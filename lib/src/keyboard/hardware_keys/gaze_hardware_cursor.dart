//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import '../text/gaze_text_graphemes.extension.dart';
import 'gaze_hardware_key_command.dart';

/// The selection after a cursor [command] on [value]. Steps by grapheme cluster (never into an emoji's surrogate pair);
/// Home / End go to the start / end of the current text line. Without [extend] a selection collapses to its start
/// (Left) or end (Right) first, like every text field does.
TextSelection gazeHardwareMoveSelection(TextEditingValue value, GazeHardwareKeyCommand command, {bool extend = false}) {
  // The grapheme helpers live on TextEditingController; a throwaway one over the value, disposed below.
  final controller = TextEditingController.fromValue(value);
  try {
    return _moveSelection(controller, command, extend: extend);
  } finally {
    controller.dispose();
  }
}

TextSelection _moveSelection(TextEditingController controller, GazeHardwareKeyCommand command, {required bool extend}) {
  final value = controller.value;
  final text = value.text;
  final sel = value.selection.isValid ? value.selection : TextSelection.collapsed(offset: text.length);
  final extent = sel.extentOffset.clamp(0, text.length);
  int lineStart(int offset) => offset <= 0 ? 0 : text.lastIndexOf('\n', offset - 1) + 1;
  int lineEnd(int offset) {
    final next = text.indexOf('\n', offset);
    return next < 0 ? text.length : next;
  }

  final int target;
  switch (command) {
    case GazeHardwareKeyCommand.moveLeft:
      if (!extend && !sel.isCollapsed) return TextSelection.collapsed(offset: sel.start);
      target = controller.graphemeBefore(extent);
    case GazeHardwareKeyCommand.moveRight:
      if (!extend && !sel.isCollapsed) return TextSelection.collapsed(offset: sel.end);
      target = controller.graphemeAfter(extent);
    case GazeHardwareKeyCommand.moveLineStart:
      target = lineStart(extent);
    case GazeHardwareKeyCommand.moveLineEnd:
      target = lineEnd(extent);
    case GazeHardwareKeyCommand.insertText:
    case GazeHardwareKeyCommand.backspace:
    case GazeHardwareKeyCommand.deleteForward:
    case GazeHardwareKeyCommand.enter:
    case GazeHardwareKeyCommand.tab:
    case GazeHardwareKeyCommand.copy:
    case GazeHardwareKeyCommand.cut:
    case GazeHardwareKeyCommand.paste:
    case GazeHardwareKeyCommand.selectAll:
    case GazeHardwareKeyCommand.undo:
    case GazeHardwareKeyCommand.redo:
      return sel;
  }
  return extend ? TextSelection(baseOffset: sel.baseOffset.clamp(0, text.length), extentOffset: target) : TextSelection.collapsed(offset: target);
}
