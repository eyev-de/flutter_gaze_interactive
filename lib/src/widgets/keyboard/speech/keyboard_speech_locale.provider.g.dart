// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'keyboard_speech_locale.provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The language of the dictation, defaults to the system locale (e.g. `de-DE`).

@ProviderFor(KeyboardSpeechToTextLocale)
final keyboardSpeechToTextLocaleProvider =
    KeyboardSpeechToTextLocaleProvider._();

/// The language of the dictation, defaults to the system locale (e.g. `de-DE`).
final class KeyboardSpeechToTextLocaleProvider
    extends $NotifierProvider<KeyboardSpeechToTextLocale, String> {
  /// The language of the dictation, defaults to the system locale (e.g. `de-DE`).
  KeyboardSpeechToTextLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keyboardSpeechToTextLocaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keyboardSpeechToTextLocaleHash();

  @$internal
  @override
  KeyboardSpeechToTextLocale create() => KeyboardSpeechToTextLocale();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$keyboardSpeechToTextLocaleHash() =>
    r'951efbfca4edefae11afdba94bf410fb28037271';

/// The language of the dictation, defaults to the system locale (e.g. `de-DE`).

abstract class _$KeyboardSpeechToTextLocale extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The languages the speech input offers.

@ProviderFor(KeyboardSpeechToTextLocales)
final keyboardSpeechToTextLocalesProvider =
    KeyboardSpeechToTextLocalesProvider._();

/// The languages the speech input offers.
final class KeyboardSpeechToTextLocalesProvider
    extends
        $NotifierProvider<
          KeyboardSpeechToTextLocales,
          AsyncValue<List<GazeSpeechLocale>>
        > {
  /// The languages the speech input offers.
  KeyboardSpeechToTextLocalesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keyboardSpeechToTextLocalesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keyboardSpeechToTextLocalesHash();

  @$internal
  @override
  KeyboardSpeechToTextLocales create() => KeyboardSpeechToTextLocales();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<GazeSpeechLocale>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<GazeSpeechLocale>>>(
        value,
      ),
    );
  }
}

String _$keyboardSpeechToTextLocalesHash() =>
    r'60e871f3700af204168212c0760ccfa4352888c5';

/// The languages the speech input offers.

abstract class _$KeyboardSpeechToTextLocales
    extends $Notifier<AsyncValue<List<GazeSpeechLocale>>> {
  AsyncValue<List<GazeSpeechLocale>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<List<GazeSpeechLocale>>,
              AsyncValue<List<GazeSpeechLocale>>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<GazeSpeechLocale>>,
                AsyncValue<List<GazeSpeechLocale>>
              >,
              AsyncValue<List<GazeSpeechLocale>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether the speech input works and offers the dictation locale: null before the first check.

@ProviderFor(KeyboardSpeechToTextAvailable)
final keyboardSpeechToTextAvailableProvider =
    KeyboardSpeechToTextAvailableProvider._();

/// Whether the speech input works and offers the dictation locale: null before the first check.
final class KeyboardSpeechToTextAvailableProvider
    extends
        $NotifierProvider<KeyboardSpeechToTextAvailable, AsyncValue<bool?>> {
  /// Whether the speech input works and offers the dictation locale: null before the first check.
  KeyboardSpeechToTextAvailableProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keyboardSpeechToTextAvailableProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keyboardSpeechToTextAvailableHash();

  @$internal
  @override
  KeyboardSpeechToTextAvailable create() => KeyboardSpeechToTextAvailable();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<bool?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<bool?>>(value),
    );
  }
}

String _$keyboardSpeechToTextAvailableHash() =>
    r'6c0bb16a18794094ac38c2b13b30a4c1ed9d5e7f';

/// Whether the speech input works and offers the dictation locale: null before the first check.

abstract class _$KeyboardSpeechToTextAvailable
    extends $Notifier<AsyncValue<bool?>> {
  AsyncValue<bool?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool?>, AsyncValue<bool?>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool?>, AsyncValue<bool?>>,
              AsyncValue<bool?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
