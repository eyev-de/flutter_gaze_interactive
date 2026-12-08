//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import '../../core/system_locale.dart';

/// The language of the keyboard layout.
enum GazeKeyboardLanguage {
  /// German layout (QWERTZ).
  german,

  /// English layout (QWERTY).
  english;

  /// German for German locales, English for every other one.
  static GazeKeyboardLanguage fromLocale(Locale locale) => locale.languageCode == 'de' ? GazeKeyboardLanguage.german : GazeKeyboardLanguage.english;

  /// The language of the operating system locale.
  static GazeKeyboardLanguage get system => fromLocale(systemLocale());
}
