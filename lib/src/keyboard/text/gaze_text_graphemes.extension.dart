//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

/// Grapheme-aware offsets: cursor moves and deletions step by grapheme cluster, never by UTF-16 code unit.
extension GazeTextGraphemes on TextEditingController {
  /// The offset of the grapheme boundary before [offset] (0 at the start). Cursor moves and deletions step by grapheme
  /// cluster, never by UTF-16 code unit: an emoji is two code units and often more, and an offset between them makes the
  /// text ill-formed, which breaks the field's layout for good.
  int graphemeBefore(int offset) {
    final clamped = offset.clamp(0, text.length);
    if (clamped <= 0) return 0;
    return text.substring(0, clamped).characters.skipLast(1).toString().length;
  }

  /// The offset of the grapheme boundary after [offset] (the text length at the end).
  int graphemeAfter(int offset) {
    final clamped = offset.clamp(0, text.length);
    if (clamped >= text.length) return text.length;
    final rest = text.substring(clamped).characters;
    return rest.isEmpty ? text.length : clamped + rest.first.length;
  }
}
