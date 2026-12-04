// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'keyboard_speech_session.provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the dictation button is listening (the state of the microphone button).

@ProviderFor(KeyboardSpeechToTextIsListening)
final keyboardSpeechToTextIsListeningProvider =
    KeyboardSpeechToTextIsListeningProvider._();

/// Whether the dictation button is listening (the state of the microphone button).
final class KeyboardSpeechToTextIsListeningProvider
    extends $NotifierProvider<KeyboardSpeechToTextIsListening, bool> {
  /// Whether the dictation button is listening (the state of the microphone button).
  KeyboardSpeechToTextIsListeningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keyboardSpeechToTextIsListeningProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keyboardSpeechToTextIsListeningHash();

  @$internal
  @override
  KeyboardSpeechToTextIsListening create() => KeyboardSpeechToTextIsListening();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$keyboardSpeechToTextIsListeningHash() =>
    r'a83f38824105c6f822b7de5ee8b5f2b55d8a934e';

/// Whether the dictation button is listening (the state of the microphone button).

abstract class _$KeyboardSpeechToTextIsListening extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The text around the cursor when the dictation started.

@ProviderFor(KeyboardSpeechToTextStatus)
final keyboardSpeechToTextStatusProvider =
    KeyboardSpeechToTextStatusProvider._();

/// The text around the cursor when the dictation started.
final class KeyboardSpeechToTextStatusProvider
    extends
        $NotifierProvider<
          KeyboardSpeechToTextStatus,
          KeyboardTextFieldStatus?
        > {
  /// The text around the cursor when the dictation started.
  KeyboardSpeechToTextStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keyboardSpeechToTextStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keyboardSpeechToTextStatusHash();

  @$internal
  @override
  KeyboardSpeechToTextStatus create() => KeyboardSpeechToTextStatus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KeyboardTextFieldStatus? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KeyboardTextFieldStatus?>(value),
    );
  }
}

String _$keyboardSpeechToTextStatusHash() =>
    r'e76435bd1cb1da0658cf46b502e3f907646da181';

/// The text around the cursor when the dictation started.

abstract class _$KeyboardSpeechToTextStatus
    extends $Notifier<KeyboardTextFieldStatus?> {
  KeyboardTextFieldStatus? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<KeyboardTextFieldStatus?, KeyboardTextFieldStatus?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<KeyboardTextFieldStatus?, KeyboardTextFieldStatus?>,
              KeyboardTextFieldStatus?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Runs a dictation on the `GazeSpeechInput` of the gaze state and writes the recognized words into a text controller.

@ProviderFor(KeyboardSpeechToText)
final keyboardSpeechToTextProvider = KeyboardSpeechToTextProvider._();

/// Runs a dictation on the `GazeSpeechInput` of the gaze state and writes the recognized words into a text controller.
final class KeyboardSpeechToTextProvider
    extends $NotifierProvider<KeyboardSpeechToText, GazeSpeechInput> {
  /// Runs a dictation on the `GazeSpeechInput` of the gaze state and writes the recognized words into a text controller.
  KeyboardSpeechToTextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keyboardSpeechToTextProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keyboardSpeechToTextHash();

  @$internal
  @override
  KeyboardSpeechToText create() => KeyboardSpeechToText();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GazeSpeechInput value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GazeSpeechInput>(value),
    );
  }
}

String _$keyboardSpeechToTextHash() =>
    r'6f476cd1d82e18a20707e2bfa1dbc0a35d6fc5b9';

/// Runs a dictation on the `GazeSpeechInput` of the gaze state and writes the recognized words into a text controller.

abstract class _$KeyboardSpeechToText extends $Notifier<GazeSpeechInput> {
  GazeSpeechInput build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GazeSpeechInput, GazeSpeechInput>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GazeSpeechInput, GazeSpeechInput>,
              GazeSpeechInput,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
