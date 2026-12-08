//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../gaze_interactive_provider.dart';
import '../../services/gaze_speech_input.dart';
import 'keyboard_speech_locale.provider.dart';
import 'keyboard_text_field_status.dart';

part 'keyboard_speech_session.provider.g.dart';

/// Whether the dictation button is listening (the state of the microphone button).
@riverpod
class GazeKeyboardSpeechToTextIsListening extends _$GazeKeyboardSpeechToTextIsListening {
  @override
  bool build() => false;

  /// The dictation started.
  void listen() => state = true;

  /// The dictation ended.
  void dismiss() => state = false;
}

/// The text around the cursor when the dictation started.
@riverpod
class GazeKeyboardSpeechToTextStatus extends _$GazeKeyboardSpeechToTextStatus {
  @override
  KeyboardTextFieldStatus? build() => null;

  /// The current status.
  KeyboardTextFieldStatus? get status => state;
  set status(KeyboardTextFieldStatus? status) => state = status;
}

/// Runs a dictation on the `GazeSpeechInput` of the gaze state and writes the recognized words into a text controller.
@Riverpod(keepAlive: true)
class GazeKeyboardSpeechToText extends _$GazeKeyboardSpeechToText {
  StreamSubscription<String>? _subscription;

  @override
  GazeSpeechInput build() {
    final speech = ref.read(gazeInteractiveProvider).speechInput;
    // Stop dictation when the provider is torn down. Use the captured instance rather than `state`: reading a provider's state inside onDispose
    // trips a Riverpod lifecycle assertion (providers must not be touched during disposal).
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      unawaited(speech.stop());
    });
    return speech;
  }

  /// Ends the dictation.
  Future<void> stop() async {
    ref.read(gazeKeyboardSpeechToTextIsListeningProvider.notifier).dismiss();
    await state.stop();
  }

  /// Starts a dictation in the current locale; the recognized words are inserted at the position stored in [gazeKeyboardSpeechToTextStatusProvider].
  Future<void> listen({required TextEditingController controller}) async {
    await _subscription?.cancel();
    final words = state.listen(localeId: ref.read(gazeKeyboardSpeechToTextLocaleProvider));
    _subscription = words.listen((recognized) => _apply(controller, recognized), onError: (Object error) => debugPrint('Speech input: $error'));
  }

  void _apply(TextEditingController controller, String recognized) {
    if (!ref.mounted) return;
    final status = ref.read(gazeKeyboardSpeechToTextStatusProvider);
    if (status == null) return;
    if (status.cursor == -1) {
      controller.text = '';
      return;
    }
    controller
      ..text = status.before + recognized + status.after
      ..selection = TextSelection.fromPosition(TextPosition(offset: status.before.length + recognized.length));
  }
}
