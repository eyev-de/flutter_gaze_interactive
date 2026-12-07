//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import 'text_graphemes.extension.dart';

/// Cursor moves of the gaze utility buttons.
extension GazeTextCursor on TextEditingController {
  void moveCursorLeft({bool selecting = false}) {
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

  void moveCursorRight({bool selecting = false}) {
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
