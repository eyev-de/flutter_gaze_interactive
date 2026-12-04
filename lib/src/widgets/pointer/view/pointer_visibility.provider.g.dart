// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pointer_visibility.provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the pointer stays faintly visible while the gaze rests (always in debug builds).

@ProviderFor(GazePointerAlwaysVisible)
final gazePointerAlwaysVisibleProvider = GazePointerAlwaysVisibleProvider._();

/// Whether the pointer stays faintly visible while the gaze rests (always in debug builds).
final class GazePointerAlwaysVisibleProvider extends $NotifierProvider<GazePointerAlwaysVisible, bool> {
  /// Whether the pointer stays faintly visible while the gaze rests (always in debug builds).
  GazePointerAlwaysVisibleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gazePointerAlwaysVisibleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gazePointerAlwaysVisibleHash();

  @$internal
  @override
  GazePointerAlwaysVisible create() => GazePointerAlwaysVisible();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }
}

String _$gazePointerAlwaysVisibleHash() => r'5c00d0ee6c8ec9b094e12e1d1459227b1e09fd34';

/// Whether the pointer stays faintly visible while the gaze rests (always in debug builds).

abstract class _$GazePointerAlwaysVisible extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

/// How many past positions the history pointer keeps.

@ProviderFor(GazePointerHistoryNumber)
final gazePointerHistoryNumberProvider = GazePointerHistoryNumberProvider._();

/// How many past positions the history pointer keeps.
final class GazePointerHistoryNumberProvider extends $NotifierProvider<GazePointerHistoryNumber, int> {
  /// How many past positions the history pointer keeps.
  GazePointerHistoryNumberProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gazePointerHistoryNumberProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gazePointerHistoryNumberHash();

  @$internal
  @override
  GazePointerHistoryNumber create() => GazePointerHistoryNumber();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<int>(value));
  }
}

String _$gazePointerHistoryNumberHash() => r'e6f875251f8edd6994aef177ba8dd834b09e58fa';

/// How many past positions the history pointer keeps.

abstract class _$GazePointerHistoryNumber extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<int, int>, int, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
