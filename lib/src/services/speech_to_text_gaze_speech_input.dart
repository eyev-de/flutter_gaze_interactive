//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'gaze_speech_input.dart';
import 'gaze_speech_locale.dart';

/// [GazeSpeechInput] on the speech_to_text plugin. The plugin is only touched when the input is used, never in the constructor.
class SpeechToTextGazeSpeechInput implements GazeSpeechInput {
  late final SpeechToText _speech = SpeechToText();
  StreamController<String>? _results;

  @override
  Future<bool> initialize({required String localeId}) async {
    final initialized = await _speech.initialize(onStatus: (value) => debugPrint('onStatus: $value'), onError: (value) => debugPrint('onError: $value'));
    final available = (await locales()).any((locale) => locale.localeId == localeId);
    return initialized && available;
  }

  @override
  Future<List<GazeSpeechLocale>> locales() async {
    final locales = await _speech.locales();
    return [for (final locale in locales) GazeSpeechLocale(localeId: locale.localeId, name: locale.name)];
  }

  @override
  Future<bool> hasPermission() => _speech.hasPermission;

  @override
  bool get isListening => _speech.isListening;

  @override
  Stream<String> listen({required String localeId}) {
    unawaited(_results?.close());
    // ignore: close_sinks, the stream stays open for a final result after stop and is closed by the next listen
    final results = _results = StreamController<String>();
    unawaited(
      _speech
          .listen(
            listenOptions: SpeechListenOptions(listenMode: ListenMode.dictation, autoPunctuation: true, cancelOnError: true, localeId: localeId),
            onResult: (result) {
              if (!results.isClosed) results.add(result.recognizedWords);
            },
          )
          .catchError((Object error, StackTrace stackTrace) {
            if (!results.isClosed) results.addError(error, stackTrace);
          }),
    );
    return results.stream;
  }

  @override
  Future<void> stop() async {
    // The result stream stays open: the final result can arrive after stop. The next listen closes it.
    await _speech.stop();
  }
}
