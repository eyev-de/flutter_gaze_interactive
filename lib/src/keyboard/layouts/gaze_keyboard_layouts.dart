//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import '../gaze_keyboard_state.dart';
import 'english_desktop_layout.dart';
import 'english_mobile_layout.dart';
import 'english_speak_layout.dart';
import 'gaze_keyboard_language.enum.dart';
import 'gaze_keyboard_platform_type.enum.dart';
import 'gaze_keyboard_row_span.dart';
import 'gaze_keyboard_type.enum.dart';
import 'german_desktop_layout.dart';
import 'german_mobile_layout.dart';
import 'german_speak_layout.dart';

/// Picks the key layout for a keyboard state and measures it.
class GazeKeyboardLayouts {
  /// Total flex units of the top rendered row of the keys grid (a GazeKey contributes its rounded widthRatio, a Spacer 1, a row span its full width).
  /// Used to inset the rows above the keys grid (text field, utility buttons, completions) by exactly one key width on each side.
  static int keyColumns(GazeKeyboardState state) {
    final keys = get(state.language, state);
    // Mirror the row removal in GazeKeyboardWidget so the measured row is the one actually rendered on top.
    if (!state.withNumbers && keys.length > 1) keys.removeAt(0);
    return GazeKeyboardRowSpan.unitsOf(keys.first);
  }

  /// Number of key rows actually rendered for this state (a row span counts as the rows it spans). Used to scale the rows above the keys grid
  /// (text field, utility buttons, completions) to the height of one key row.
  static int rowCount(GazeKeyboardState state) {
    final keys = get(state.language, state);
    // Mirror the row removal in GazeKeyboardWidget so the count matches what is rendered.
    if (!state.withNumbers && keys.length > 1) keys.removeAt(0);
    return keys.fold(0, (rows, row) => rows + GazeKeyboardRowSpan.rowCountOf(row));
  }

  /// The rows of keys of [lang] for the type and platform type of [keyboardState].
  static List<List<Widget>> get(GazeKeyboardLanguage lang, GazeKeyboardState keyboardState) {
    final mobile = keyboardState.keyboardPlatformType == GazeKeyboardPlatformType.mobile;
    switch (keyboardState.type) {
      case GazeKeyboardType.extended:
      case GazeKeyboardType.editor:
      case GazeKeyboardType.email:
        return switch (lang) {
          GazeKeyboardLanguage.german => mobile ? germanMobileLayout(keyboardState) : germanDesktopLayout(keyboardState),
          GazeKeyboardLanguage.english => mobile ? englishMobileLayout(keyboardState) : englishDesktopLayout(keyboardState),
        };
      case GazeKeyboardType.speak:
        return switch (lang) {
          GazeKeyboardLanguage.german => germanSpeakLayout(keyboardState),
          GazeKeyboardLanguage.english => englishSpeakLayout(keyboardState),
        };
    }
  }
}
