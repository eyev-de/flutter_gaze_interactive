// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'keyboard_speech_locale.provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The language of the dictation, defaults to the system locale (e.g. `de-DE`).

@ProviderFor(GazeKeyboardSpeechToTextLocale)
final gazeKeyboardSpeechToTextLocaleProvider = GazeKeyboardSpeechToTextLocaleProvider._();

/// The language of the dictation, defaults to the system locale (e.g. `de-DE`).
final class GazeKeyboardSpeechToTextLocaleProvider extends $NotifierProvider<GazeKeyboardSpeechToTextLocale, String> {
  /// The language of the dictation, defaults to the system locale (e.g. `de-DE`).
  GazeKeyboardSpeechToTextLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gazeKeyboardSpeechToTextLocaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gazeKeyboardSpeechToTextLocaleHash();

  @$internal
  @override
  GazeKeyboardSpeechToTextLocale create() => GazeKeyboardSpeechToTextLocale();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<String>(value));
  }
}

String _$gazeKeyboardSpeechToTextLocaleHash() => r'ed945fef36fbc572ecc22e89ba296526a7b080d1';

/// The language of the dictation, defaults to the system locale (e.g. `de-DE`).

abstract class _$GazeKeyboardSpeechToTextLocale extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<String, String>, String, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

/// The languages the speech input offers.

@ProviderFor(GazeKeyboardSpeechToTextLocales)
final gazeKeyboardSpeechToTextLocalesProvider = GazeKeyboardSpeechToTextLocalesProvider._();

/// The languages the speech input offers.
final class GazeKeyboardSpeechToTextLocalesProvider extends $NotifierProvider<GazeKeyboardSpeechToTextLocales, AsyncValue<List<GazeSpeechLocale>>> {
  /// The languages the speech input offers.
  GazeKeyboardSpeechToTextLocalesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gazeKeyboardSpeechToTextLocalesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gazeKeyboardSpeechToTextLocalesHash();

  @$internal
  @override
  GazeKeyboardSpeechToTextLocales create() => GazeKeyboardSpeechToTextLocales();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<GazeSpeechLocale>> value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<AsyncValue<List<GazeSpeechLocale>>>(value));
  }
}

String _$gazeKeyboardSpeechToTextLocalesHash() => r'79ae36b1ea6aad0dc143bcfae926aa456418b67f';

/// The languages the speech input offers.

abstract class _$GazeKeyboardSpeechToTextLocales extends $Notifier<AsyncValue<List<GazeSpeechLocale>>> {
  AsyncValue<List<GazeSpeechLocale>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<GazeSpeechLocale>>, AsyncValue<List<GazeSpeechLocale>>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<GazeSpeechLocale>>, AsyncValue<List<GazeSpeechLocale>>>,
              AsyncValue<List<GazeSpeechLocale>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether the speech input works and offers the dictation locale: null before the first check.

@ProviderFor(GazeKeyboardSpeechToTextAvailable)
final gazeKeyboardSpeechToTextAvailableProvider = GazeKeyboardSpeechToTextAvailableProvider._();

/// Whether the speech input works and offers the dictation locale: null before the first check.
final class GazeKeyboardSpeechToTextAvailableProvider extends $NotifierProvider<GazeKeyboardSpeechToTextAvailable, AsyncValue<bool?>> {
  /// Whether the speech input works and offers the dictation locale: null before the first check.
  GazeKeyboardSpeechToTextAvailableProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gazeKeyboardSpeechToTextAvailableProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gazeKeyboardSpeechToTextAvailableHash();

  @$internal
  @override
  GazeKeyboardSpeechToTextAvailable create() => GazeKeyboardSpeechToTextAvailable();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<bool?> value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<AsyncValue<bool?>>(value));
  }
}

String _$gazeKeyboardSpeechToTextAvailableHash() => r'2397fa57b52d8e3b1f2562b5968a916ecd393071';

/// Whether the speech input works and offers the dictation locale: null before the first check.

abstract class _$GazeKeyboardSpeechToTextAvailable extends $Notifier<AsyncValue<bool?>> {
  AsyncValue<bool?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool?>, AsyncValue<bool?>>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<AsyncValue<bool?>, AsyncValue<bool?>>, AsyncValue<bool?>, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
