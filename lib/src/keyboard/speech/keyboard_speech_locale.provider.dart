//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/gaze_platform.dart';
import '../../core/system_locale.dart';
import '../../gaze_interactive_provider.dart';
import '../../services/gaze_speech_locale.dart';

part 'keyboard_speech_locale.provider.g.dart';

/// The language of the dictation, defaults to the system locale (e.g. `de-DE`).
@Riverpod(keepAlive: true)
class GazeKeyboardSpeechToTextLocale extends _$GazeKeyboardSpeechToTextLocale {
  @override
  String build() => systemLocaleId();

  /// The current locale id.
  String get locale => state;
  set locale(String value) => state = value;
}

/// The languages the speech input offers.
@Riverpod(keepAlive: true)
class GazeKeyboardSpeechToTextLocales extends _$GazeKeyboardSpeechToTextLocales {
  @override
  AsyncValue<List<GazeSpeechLocale>> build() {
    _load();
    return const AsyncValue.loading();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (await _blockedInMacOSDebug(ref)) return const <GazeSpeechLocale>[];
      return ref.read(gazeInteractiveProvider).speechInput.locales();
    });
  }
}

/// Whether the speech input works and offers the dictation locale: null before the first check.
@Riverpod(keepAlive: true)
class GazeKeyboardSpeechToTextAvailable extends _$GazeKeyboardSpeechToTextAvailable {
  @override
  AsyncValue<bool?> build() {
    init();
    return const AsyncValue.data(null);
  }

  /// Starts the speech input and checks it again.
  Future<void> init() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_initialize);
  }

  Future<bool> _initialize() async {
    if (await _blockedInMacOSDebug(ref)) return false;
    final locale = ref.read(gazeKeyboardSpeechToTextLocaleProvider);
    final available = await ref.read(gazeInteractiveProvider).speechInput.initialize(localeId: locale == 'en-UK' ? 'en-GB' : locale);
    return ref.mounted && available;
  }
}

/// macOS debug builds started via `flutter run` must not ask for the speech permission: macOS attributes the request to the terminal and kills
/// the app. Without a permission granted earlier the speech input is treated as unavailable there (see the microphone button).
Future<bool> _blockedInMacOSDebug(Ref ref) async {
  if (!kDebugMode || !GazePlatform.isMacOS) return false;
  return !await ref.read(gazeInteractiveProvider).speechInput.hasPermission();
}
