//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import '../core/system_locale.dart';

/// A language the speech input can recognize.
class GazeSpeechLocale {
  /// Creates a locale with its [localeId] (e.g. `de-DE`) and display [name] (e.g. `German (Germany)`).
  const GazeSpeechLocale({required this.localeId, required this.name});

  /// Identifier passed to `GazeSpeechInput.listen`.
  final String localeId;

  /// Human readable name, starting with the language.
  final String name;

  /// Whether this locale is [id], regardless of the separator: Android reports `de_DE`, while BCP-47 ids use `de-DE`.
  bool matchesId(String id) => localeId.replaceAll('_', '-') == id.replaceAll('_', '-');

  /// Whether this is the locale of the operating system.
  bool get equalsSystemLocale => matchesId(systemLocaleId());

  /// The language part of [name] (its first word).
  String get language => RegExp(r'^\S+').firstMatch(name)?.group(0) ?? '';
}

/// Helpers for a list of speech locales.
extension GazeSpeechLocaleListExtension on List<GazeSpeechLocale> {
  /// The locale of the operating system, or null when the speech input does not offer it.
  GazeSpeechLocale? get systemLocale {
    for (final locale in this) {
      if (locale.equalsSystemLocale) return locale;
    }
    return null;
  }
}
