//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

/// The special function of a `GazeKey`.
enum GazeKeyType {
  /// A plain key that inserts its content.
  none,

  /// Ctrl modifier toggle.
  ctrl,

  /// Alt modifier toggle.
  alt,

  /// Windows / Command key (no function yet).
  win,

  /// Shift toggle: the next key is shifted.
  shift,

  /// Caps lock toggle.
  caps,

  /// Enter key (inserts a line break in an editor keyboard).
  enter,

  /// Backspace key.
  del,

  /// Tab key (inserts a tab in an editor keyboard).
  tab,

  /// Closes the keyboard.
  close,

  /// Toggles between letters and signs.
  signs;

  /// The key color of this type: [customColor] (the accent) for the toggle and action keys, else [fallbackColor].
  Color defaultColor({required Color customColor, required Color fallbackColor}) {
    return switch (this) {
      GazeKeyType.caps => customColor,
      GazeKeyType.shift => customColor,
      GazeKeyType.enter => customColor,
      GazeKeyType.tab => customColor,
      GazeKeyType.signs => customColor,
      GazeKeyType.close => customColor,
      _ => fallbackColor,
    };
  }
}
