//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

/// What a hardware key press does to the gaze keyboard text.
enum GazeHardwareKeyCommand {
  /// Inserts the characters of the key.
  insertText,

  /// Deletes the character (or the selection) before the caret.
  backspace,

  /// Deletes the character (or the selection) after the caret.
  deleteForward,

  /// Moves the caret one character to the left.
  moveLeft,

  /// Moves the caret one character to the right.
  moveRight,

  /// Moves the caret to the start of the line.
  moveLineStart,

  /// Moves the caret to the end of the line.
  moveLineEnd,

  /// Enter key (inserts a line break in an editor keyboard only).
  enter,

  /// Tab key (inserts a tab in an editor keyboard only).
  tab,

  /// Copies the selection to the clipboard (nothing without a selection).
  copy,

  /// Cuts the selection to the clipboard (nothing without a selection).
  cut,

  /// Pastes the clipboard at the caret.
  paste,

  /// Selects all text.
  selectAll,

  /// Undoes the last edit.
  undo,

  /// Redoes the last undone edit.
  redo,
}
