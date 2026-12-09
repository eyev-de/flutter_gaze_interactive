//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'gaze_speech_locale.dart';

/// Speech-to-text engine behind the dictation button of the gaze keyboard. Hosts can replace the default `SpeechToTextGazeSpeechInput`.
abstract class GazeSpeechInput {
  /// Starts the engine; completes with true when it works and recognizes [localeId].
  Future<bool> initialize({required String localeId});

  /// The languages the engine can recognize.
  Future<List<GazeSpeechLocale>> locales();

  /// Whether the microphone and speech recognition permissions are already granted. Reads the status only, never asks the user.
  Future<bool> hasPermission();

  /// Whether the engine is listening right now.
  bool get isListening;

  /// Starts dictation in [localeId]. The stream emits the words recognized so far (a growing text) and ends when the next dictation starts, so
  /// a final result that arrives right after [stop] is still delivered.
  Stream<String> listen({required String localeId});

  /// Stops listening.
  Future<void> stop();
}
