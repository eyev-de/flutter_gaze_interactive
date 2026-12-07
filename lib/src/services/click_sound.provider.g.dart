// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'click_sound.provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Plays the configured click sound; awaitable by host apps (e.g. to preview the sound in the settings). With `defaultVolume` set the default volume
/// is used instead of the configured one.

@ProviderFor(buttonMaybePlaySound)
final buttonMaybePlaySoundProvider = ButtonMaybePlaySoundFamily._();

/// Plays the configured click sound; awaitable by host apps (e.g. to preview the sound in the settings). With `defaultVolume` set the default volume
/// is used instead of the configured one.

final class ButtonMaybePlaySoundProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Plays the configured click sound; awaitable by host apps (e.g. to preview the sound in the settings). With `defaultVolume` set the default volume
  /// is used instead of the configured one.
  ButtonMaybePlaySoundProvider._({
    required ButtonMaybePlaySoundFamily super.from,
    required bool super.argument,
  }) : super(
         retry: null,
         name: r'buttonMaybePlaySoundProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$buttonMaybePlaySoundHash();

  @override
  String toString() {
    return r'buttonMaybePlaySoundProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as bool;
    return buttonMaybePlaySound(ref, defaultVolume: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ButtonMaybePlaySoundProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$buttonMaybePlaySoundHash() =>
    r'02f7e6ccb2207f5ae153ca929ec2e4847bc34236';

/// Plays the configured click sound; awaitable by host apps (e.g. to preview the sound in the settings). With `defaultVolume` set the default volume
/// is used instead of the configured one.

final class ButtonMaybePlaySoundFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<void>, bool> {
  ButtonMaybePlaySoundFamily._()
    : super(
        retry: null,
        name: r'buttonMaybePlaySoundProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Plays the configured click sound; awaitable by host apps (e.g. to preview the sound in the settings). With `defaultVolume` set the default volume
  /// is used instead of the configured one.

  ButtonMaybePlaySoundProvider call({bool defaultVolume = false}) =>
      ButtonMaybePlaySoundProvider._(argument: defaultVolume, from: this);

  @override
  String toString() => r'buttonMaybePlaySoundProvider';
}
