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

import '../../../core/limited_queue.dart';
import '../../../gaze_interactive_provider.dart';
import '../gaze_pointer_type.enum.dart';
import 'pointer_visibility.provider.dart';

part 'pointer_view.provider.g.dart';

/// Whether the gaze moved recently; turns false after 1.2 s without movement.
@riverpod
class PointerIsMoving extends _$PointerIsMoving {
  /// Pending timer that turns the state false once the gaze stopped moving.
  Timer? timer;

  @override
  bool build() {
    ref.onDispose(() => timer?.cancel());
    return true;
  }

  /// The gaze moved.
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

  /// Rebuilds the opacity from its sources.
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
    final double size = ref.watch(ref.read(gazeInteractiveProvider).pointerStyleSetting.select((style) => style.size));
    return switch (type) {
      GazePointerType.history => size / 2,
      GazePointerType.passive => size,
    };
  }
}

/// Gaze Pointer Offset: the top left of the drawn pointer.
@riverpod
class PointerOffset extends _$PointerOffset {
  @override
  Offset build() => const Offset(200, 200);

  /// Sets the initial position without recording it in the history.
  Offset get initialOffset => state;
  set initialOffset(Offset offset) => state = offset;

  /// Moves the pointer and records the position in the history.
  void update({required Offset offset}) {
    state = offset;
    ref.read(pointerHistoryProvider.notifier).addLimited(offset: offset);
  }
}

/// The recent pointer positions, newest first.
@riverpod
class PointerHistory extends _$PointerHistory {
  @override
  Queue<(GlobalKey key, Offset offset)> build() => Queue();

  /// Adds [offset] and drops the oldest positions beyond the limit.
  ///
  /// Called on every gaze sample: the limit is read, never watched, because each
  /// `ref.watch` outside of `build` adds a subscription that is only dropped on rebuild.
  void addLimited({required Offset offset}) {
    final limit = ref.read(gazePointerHistoryNumberProvider);
    state.addWithLimit((GlobalKey(), offset), limit);
  }

  /// Drops the oldest position.
  void removeLast() => state.removeLast();
}
