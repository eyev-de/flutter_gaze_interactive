//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

/// The text around the cursor when dictation started: the recognized words are inserted between [before] and [after].
class KeyboardTextFieldStatus {
  /// Creates a status; a [cursor] of -1 means "the text was deleted, clear the field".
  KeyboardTextFieldStatus({this.before = '', this.after = '', required this.cursor});

  /// The text before the cursor.
  final String before;

  /// The text after the cursor.
  final String after;

  /// The cursor offset, -1 after the text was deleted.
  final int cursor;
}
