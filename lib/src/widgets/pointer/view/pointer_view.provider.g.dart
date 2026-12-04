// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pointer_view.provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the gaze moved recently; turns false after 1.2 s without movement.

@ProviderFor(PointerIsMoving)
final pointerIsMovingProvider = PointerIsMovingProvider._();

/// Whether the gaze moved recently; turns false after 1.2 s without movement.
final class PointerIsMovingProvider
    extends $NotifierProvider<PointerIsMoving, bool> {
  /// Whether the gaze moved recently; turns false after 1.2 s without movement.
  PointerIsMovingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pointerIsMovingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pointerIsMovingHash();

  @$internal
  @override
  PointerIsMoving create() => PointerIsMoving();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$pointerIsMovingHash() => r'1b8ce36b3352a45ba2cd969ced738e780eed33b6';

/// Whether the gaze moved recently; turns false after 1.2 s without movement.

abstract class _$PointerIsMoving extends $Notifier<bool> {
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

/// Gaze Pointer appears shortly and is then faded out -> current opacity

@ProviderFor(PointerOpacity)
final pointerOpacityProvider = PointerOpacityProvider._();

/// Gaze Pointer appears shortly and is then faded out -> current opacity
final class PointerOpacityProvider
    extends $NotifierProvider<PointerOpacity, double> {
  /// Gaze Pointer appears shortly and is then faded out -> current opacity
  PointerOpacityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pointerOpacityProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pointerOpacityHash();

  @$internal
  @override
  PointerOpacity create() => PointerOpacity();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$pointerOpacityHash() => r'7b76a48dd3523a99c65242b773bafbb69988df51';

/// Gaze Pointer appears shortly and is then faded out -> current opacity

abstract class _$PointerOpacity extends $Notifier<double> {
  double build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double, double>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double, double>,
              double,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Gaze Pointer Color: the color of the pointer style, for every [GazePointerType].

@ProviderFor(PointerColor)
final pointerColorProvider = PointerColorFamily._();

/// Gaze Pointer Color: the color of the pointer style, for every [GazePointerType].
final class PointerColorProvider
    extends $NotifierProvider<PointerColor, Color> {
  /// Gaze Pointer Color: the color of the pointer style, for every [GazePointerType].
  PointerColorProvider._({
    required PointerColorFamily super.from,
    required GazePointerType super.argument,
  }) : super(
         retry: null,
         name: r'pointerColorProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pointerColorHash();

  @override
  String toString() {
    return r'pointerColorProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PointerColor create() => PointerColor();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Color value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Color>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PointerColorProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pointerColorHash() => r'c4170ecb754d9539e1a5930c186f5ec3ffd47fbc';

/// Gaze Pointer Color: the color of the pointer style, for every [GazePointerType].

final class PointerColorFamily extends $Family
    with
        $ClassFamilyOverride<
          PointerColor,
          Color,
          Color,
          Color,
          GazePointerType
        > {
  PointerColorFamily._()
    : super(
        retry: null,
        name: r'pointerColorProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gaze Pointer Color: the color of the pointer style, for every [GazePointerType].

  PointerColorProvider call({required GazePointerType type}) =>
      PointerColorProvider._(argument: type, from: this);

  @override
  String toString() => r'pointerColorProvider';
}

/// Gaze Pointer Color: the color of the pointer style, for every [GazePointerType].

abstract class _$PointerColor extends $Notifier<Color> {
  late final _$args = ref.$arg as GazePointerType;
  GazePointerType get type => _$args;

  Color build({required GazePointerType type});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Color, Color>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Color, Color>,
              Color,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(type: _$args));
  }
}

/// Gaze Pointer Circle Size

@ProviderFor(PointerSize)
final pointerSizeProvider = PointerSizeFamily._();

/// Gaze Pointer Circle Size
final class PointerSizeProvider extends $NotifierProvider<PointerSize, double> {
  /// Gaze Pointer Circle Size
  PointerSizeProvider._({
    required PointerSizeFamily super.from,
    required GazePointerType super.argument,
  }) : super(
         retry: null,
         name: r'pointerSizeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pointerSizeHash();

  @override
  String toString() {
    return r'pointerSizeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PointerSize create() => PointerSize();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PointerSizeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pointerSizeHash() => r'12d4d1b2dabc346caae2b953b6e12888f9fd8a00';

/// Gaze Pointer Circle Size

final class PointerSizeFamily extends $Family
    with
        $ClassFamilyOverride<
          PointerSize,
          double,
          double,
          double,
          GazePointerType
        > {
  PointerSizeFamily._()
    : super(
        retry: null,
        name: r'pointerSizeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gaze Pointer Circle Size

  PointerSizeProvider call({required GazePointerType type}) =>
      PointerSizeProvider._(argument: type, from: this);

  @override
  String toString() => r'pointerSizeProvider';
}

/// Gaze Pointer Circle Size

abstract class _$PointerSize extends $Notifier<double> {
  late final _$args = ref.$arg as GazePointerType;
  GazePointerType get type => _$args;

  double build({required GazePointerType type});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double, double>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double, double>,
              double,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(type: _$args));
  }
}

/// Gaze Pointer Offset: the top left of the drawn pointer.

@ProviderFor(PointerOffset)
final pointerOffsetProvider = PointerOffsetProvider._();

/// Gaze Pointer Offset: the top left of the drawn pointer.
final class PointerOffsetProvider
    extends $NotifierProvider<PointerOffset, Offset> {
  /// Gaze Pointer Offset: the top left of the drawn pointer.
  PointerOffsetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pointerOffsetProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pointerOffsetHash();

  @$internal
  @override
  PointerOffset create() => PointerOffset();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Offset value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Offset>(value),
    );
  }
}

String _$pointerOffsetHash() => r'b865fafaeea979307ea9327532cc8cfc2748eb1b';

/// Gaze Pointer Offset: the top left of the drawn pointer.

abstract class _$PointerOffset extends $Notifier<Offset> {
  Offset build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Offset, Offset>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Offset, Offset>,
              Offset,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The recent pointer positions, newest first.

@ProviderFor(PointerHistory)
final pointerHistoryProvider = PointerHistoryProvider._();

/// The recent pointer positions, newest first.
final class PointerHistoryProvider
    extends
        $NotifierProvider<
          PointerHistory,
          Queue<(GlobalKey<State<StatefulWidget>>, Offset)>
        > {
  /// The recent pointer positions, newest first.
  PointerHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pointerHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pointerHistoryHash();

  @$internal
  @override
  PointerHistory create() => PointerHistory();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Queue<(GlobalKey<State<StatefulWidget>>, Offset)> value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<Queue<(GlobalKey<State<StatefulWidget>>, Offset)>>(
            value,
          ),
    );
  }
}

String _$pointerHistoryHash() => r'5287b52caf12e35d985f7e96088f9c299b829105';

/// The recent pointer positions, newest first.

abstract class _$PointerHistory
    extends $Notifier<Queue<(GlobalKey<State<StatefulWidget>>, Offset)>> {
  Queue<(GlobalKey<State<StatefulWidget>>, Offset)> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              Queue<(GlobalKey<State<StatefulWidget>>, Offset)>,
              Queue<(GlobalKey<State<StatefulWidget>>, Offset)>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                Queue<(GlobalKey<State<StatefulWidget>>, Offset)>,
                Queue<(GlobalKey<State<StatefulWidget>>, Offset)>
              >,
              Queue<(GlobalKey<State<StatefulWidget>>, Offset)>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
