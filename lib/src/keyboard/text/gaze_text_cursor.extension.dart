//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import 'gaze_text_graphemes.extension.dart';

/// Cursor moves of the gaze utility buttons.
extension GazeTextCursor on TextEditingController {
  /// Moves the cursor one grapheme toward the end of the text; with [selecting] it extends the selection instead.
  void moveCursorRight({bool selecting = false}) {
    int baseOffset = selection.baseOffset;
    int extentOffset = selection.extentOffset;
    // Grapheme steps, so the caret can never land inside an emoji's surrogate pair (see backspace).
    if (selecting) {
      extentOffset = graphemeAfter(selection.extentOffset);
    } else {
      baseOffset = extentOffset = graphemeAfter(selection.extentOffset);
    }
    value = TextEditingValue(
      text: text,
      selection: TextSelection(baseOffset: baseOffset, extentOffset: extentOffset),
    );
  }

  /// Moves the cursor one grapheme toward the start of the text; with [selecting] it extends the selection instead.
  void moveCursorLeft({bool selecting = false}) {
    int baseOffset = selection.baseOffset;
    int extentOffset = selection.extentOffset;
    if (selecting) {
      baseOffset = graphemeBefore(selection.baseOffset);
    } else {
      baseOffset = extentOffset = graphemeBefore(selection.baseOffset);
    }
    value = TextEditingValue(
      text: text,
      selection: TextSelection(baseOffset: baseOffset, extentOffset: extentOffset),
    );
  }

  /// Moves the cursor to the end of the text.
  void moveCursorMostRight() {
    int baseOffset = selection.baseOffset;
    int extentOffset = selection.extentOffset;
    baseOffset = extentOffset = text.length;
    value = TextEditingValue(
      text: text,
      selection: TextSelection(baseOffset: baseOffset, extentOffset: extentOffset),
    );
  }
}
