//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui';

/// The operating system locale.
Locale systemLocale() => PlatformDispatcher.instance.locale;

/// The operating system locale as a BCP-47 id such as `de-DE` (just `de` without a country).
String systemLocaleId() {
  final locale = systemLocale();
  final country = locale.countryCode;
  return country == null || country.isEmpty ? locale.languageCode : '${locale.languageCode}-$country';
}
