//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import '../../core/system_locale.dart';

/// The language of the keyboard layout.
enum Language {
  /// German layout (QWERTZ).
  german,

  /// English layout (QWERTY).
  english;

  /// German for German locales, English for every other one.
  static Language fromLocale(Locale locale) => locale.languageCode == 'de' ? Language.german : Language.english;

  /// The language of the operating system locale.
  static Language get system => fromLocale(systemLocale());
}
