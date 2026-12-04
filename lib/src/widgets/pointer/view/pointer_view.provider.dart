//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../api.dart';
import '../../../core/limited_queue.dart';

part 'pointer_view.provider.g.dart';

/// Animation Controller
@riverpod
class PointerAnimationController extends _$PointerAnimationController {
  @override
  AnimationController build({required TickerProvider vsync}) {
    return AnimationController(
      vsync: vsync,
      duration: Duration(milliseconds: ref.watch(ref.read(gazeInteractiveProvider).duration)),
    );
  }
}

// Animation
@riverpod
class PointerAnimation extends _$PointerAnimation {
  @override
  Animation<double> build({required TickerProvider vsync}) {
    return Tween<double>(begin: 0, end: 1).animate(ref.watch(pointerAnimationControllerProvider(vsync: vsync)));
  }
}

@riverpod
class PointerIsMoving extends _$PointerIsMoving {
  Timer? timer;

  @override
  bool build() {
    ref.onDispose(() => timer?.cancel());
    return true;
  }

  void move() {
    if (timer != null) {
      timer?.cancel();
      state = true;
    }
    // time delay when no more movement is detected
    timer = Timer(const Duration(milliseconds: 1200), () {
      state = false;
    });
  }
}

/// Gaze Pointer appears shortly and is then faded out -> current opacity
@riverpod
class PointerOpacity extends _$PointerOpacity {
  @override
  double build() {
    final defaultOpacity = ref.watch(ref.read(gazeInteractiveProvider).pointerStyleSetting.select((style) => style.opacity));
    final isMoving = ref.watch(pointerIsMovingProvider);
    final pointerAlwaysVisible = ref.watch(gazePointerAlwaysVisibleProvider);

    // Hide gaze pointer if no movements have been registered
    // -> debug: still visible to move
    // -> release: no longer visible
    if (isMoving == false) return pointerAlwaysVisible ? 0.2 : 0.0;
    return defaultOpacity;
  }

  void reset() => ref.invalidateSelf();
}

/// Gaze Pointer Color: the color of the pointer style, for every [GazePointerType].
@riverpod
class PointerColor extends _$PointerColor {
  @override
  Color build({required GazePointerType type}) => ref.watch(ref.read(gazeInteractiveProvider).pointerStyleSetting.select((style) => style.color));
}

/// Gaze Pointer Circle Size
@riverpod
class PointerSize extends _$PointerSize {
  @override
  double build({required GazePointerType type}) {
    final double _size = ref.watch(ref.read(gazeInteractiveProvider).pointerStyleSetting.select((style) => style.size));
    return switch (type) {
      GazePointerType.active => _size / 1.5,
      GazePointerType.history => _size / 2,
      _ => _size,
    };
  }
}

/// Gaze Pointer Offset
@riverpod
class PointerOffset extends _$PointerOffset {
  @override
  Offset build() => const Offset(200, 200);

  void update({required Offset offset}) {
    state = offset;
    ref.read(pointerHistoryProvider.notifier).addLimited(offset: offset);
  }
}

@riverpod
class PointerHistory extends _$PointerHistory {
  @override
  Queue<(GlobalKey key, Offset offset)> build() => Queue();

  void addLimited({required Offset offset}) {
    final limit = ref.watch(gazePointerHistoryNumberProvider);
    state.addWithLimit((GlobalKey(), offset), limit);
  }

  void removeLast() => state.removeLast();
}

/// Gaze Pointer Fixation Point
@Riverpod(keepAlive: true)
class PointerFixationPoint extends _$PointerFixationPoint {
  @override
  Offset build() => const Offset(0, 0);

  Offset get point => state;
  set point(Offset offset) => state = offset;
}

/// Gaze Pointer Fixation Radius
@Riverpod(keepAlive: true)
class PointerFixationRadius extends _$PointerFixationRadius {
  @override
  double build() => ref.watch(ref.read(gazeInteractiveProvider).fixationRadius);

  double get radius => state;
  set radius(double radius) => state = radius;
}
