// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'click_sound.provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Plays the configured click sound; awaitable by host apps (e.g. to preview the sound in the settings). With `defaultVolume` set the default volume
/// is used instead of the configured one.

@ProviderFor(gazeButtonMaybePlaySound)
final gazeButtonMaybePlaySoundProvider = GazeButtonMaybePlaySoundFamily._();

/// Plays the configured click sound; awaitable by host apps (e.g. to preview the sound in the settings). With `defaultVolume` set the default volume
/// is used instead of the configured one.

final class GazeButtonMaybePlaySoundProvider extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Plays the configured click sound; awaitable by host apps (e.g. to preview the sound in the settings). With `defaultVolume` set the default volume
  /// is used instead of the configured one.
  GazeButtonMaybePlaySoundProvider._({required GazeButtonMaybePlaySoundFamily super.from, required bool super.argument})
    : super(retry: null, name: r'gazeButtonMaybePlaySoundProvider', isAutoDispose: true, dependencies: null, $allTransitiveDependencies: null);

  @override
  String debugGetCreateSourceHash() => _$gazeButtonMaybePlaySoundHash();

  @override
  String toString() {
    return r'gazeButtonMaybePlaySoundProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as bool;
    return gazeButtonMaybePlaySound(ref, defaultVolume: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GazeButtonMaybePlaySoundProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$gazeButtonMaybePlaySoundHash() => r'a6c564dca41c3ce252de74d77acdc96e82a1fc9b';

/// Plays the configured click sound; awaitable by host apps (e.g. to preview the sound in the settings). With `defaultVolume` set the default volume
/// is used instead of the configured one.

final class GazeButtonMaybePlaySoundFamily extends $Family with $FunctionalFamilyOverride<FutureOr<void>, bool> {
  GazeButtonMaybePlaySoundFamily._()
    : super(retry: null, name: r'gazeButtonMaybePlaySoundProvider', dependencies: null, $allTransitiveDependencies: null, isAutoDispose: true);

  /// Plays the configured click sound; awaitable by host apps (e.g. to preview the sound in the settings). With `defaultVolume` set the default volume
  /// is used instead of the configured one.

  GazeButtonMaybePlaySoundProvider call({bool defaultVolume = false}) => GazeButtonMaybePlaySoundProvider._(argument: defaultVolume, from: this);

  @override
  String toString() => r'gazeButtonMaybePlaySoundProvider';
}
