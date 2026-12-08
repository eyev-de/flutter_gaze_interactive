// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'keyboard_speech_session.provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the dictation button is listening (the state of the microphone button).

@ProviderFor(GazeKeyboardSpeechToTextIsListening)
final gazeKeyboardSpeechToTextIsListeningProvider = GazeKeyboardSpeechToTextIsListeningProvider._();

/// Whether the dictation button is listening (the state of the microphone button).
final class GazeKeyboardSpeechToTextIsListeningProvider extends $NotifierProvider<GazeKeyboardSpeechToTextIsListening, bool> {
  /// Whether the dictation button is listening (the state of the microphone button).
  GazeKeyboardSpeechToTextIsListeningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gazeKeyboardSpeechToTextIsListeningProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gazeKeyboardSpeechToTextIsListeningHash();

  @$internal
  @override
  GazeKeyboardSpeechToTextIsListening create() => GazeKeyboardSpeechToTextIsListening();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }
}

String _$gazeKeyboardSpeechToTextIsListeningHash() => r'c6cfac2b4b49ca947bcb95e443ef4de63d288b4f';

/// Whether the dictation button is listening (the state of the microphone button).

abstract class _$GazeKeyboardSpeechToTextIsListening extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

/// The text around the cursor when the dictation started.

@ProviderFor(GazeKeyboardSpeechToTextStatus)
final gazeKeyboardSpeechToTextStatusProvider = GazeKeyboardSpeechToTextStatusProvider._();

/// The text around the cursor when the dictation started.
final class GazeKeyboardSpeechToTextStatusProvider extends $NotifierProvider<GazeKeyboardSpeechToTextStatus, KeyboardTextFieldStatus?> {
  /// The text around the cursor when the dictation started.
  GazeKeyboardSpeechToTextStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gazeKeyboardSpeechToTextStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gazeKeyboardSpeechToTextStatusHash();

  @$internal
  @override
  GazeKeyboardSpeechToTextStatus create() => GazeKeyboardSpeechToTextStatus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KeyboardTextFieldStatus? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<KeyboardTextFieldStatus?>(value));
  }
}

String _$gazeKeyboardSpeechToTextStatusHash() => r'a3f1cd675655ec2c19907a2b543d53777ea105bc';

/// The text around the cursor when the dictation started.

abstract class _$GazeKeyboardSpeechToTextStatus extends $Notifier<KeyboardTextFieldStatus?> {
  KeyboardTextFieldStatus? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<KeyboardTextFieldStatus?, KeyboardTextFieldStatus?>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<KeyboardTextFieldStatus?, KeyboardTextFieldStatus?>, KeyboardTextFieldStatus?, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

/// Runs a dictation on the `GazeSpeechInput` of the gaze state and writes the recognized words into a text controller.

@ProviderFor(GazeKeyboardSpeechToText)
final gazeKeyboardSpeechToTextProvider = GazeKeyboardSpeechToTextProvider._();

/// Runs a dictation on the `GazeSpeechInput` of the gaze state and writes the recognized words into a text controller.
final class GazeKeyboardSpeechToTextProvider extends $NotifierProvider<GazeKeyboardSpeechToText, GazeSpeechInput> {
  /// Runs a dictation on the `GazeSpeechInput` of the gaze state and writes the recognized words into a text controller.
  GazeKeyboardSpeechToTextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gazeKeyboardSpeechToTextProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gazeKeyboardSpeechToTextHash();

  @$internal
  @override
  GazeKeyboardSpeechToText create() => GazeKeyboardSpeechToText();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GazeSpeechInput value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<GazeSpeechInput>(value));
  }
}

String _$gazeKeyboardSpeechToTextHash() => r'1e6bb02ef9f51f6d5637f5c4bf814965cc549f5a';

/// Runs a dictation on the `GazeSpeechInput` of the gaze state and writes the recognized words into a text controller.

abstract class _$GazeKeyboardSpeechToText extends $Notifier<GazeSpeechInput> {
  GazeSpeechInput build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GazeSpeechInput, GazeSpeechInput>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<GazeSpeechInput, GazeSpeechInput>, GazeSpeechInput, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
