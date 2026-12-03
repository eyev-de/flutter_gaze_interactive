//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import 'dwell_group.dart';
import 'element_type.dart';

final class GazeElementData {
  GazeElementData({
    required this.key,
    this.route,
    this.type = GazeElementType.all,
    this.onGazeEnter,
    this.onGazeLeave,
    this.onGaze,
    this.onScroll,
    this.onFixation,
    this.snappable = true,
    this.dwellMs,
    this.dwellGroup = GazeDwellGroup.standard,
  });
  final GlobalKey key;
  final String? route;
  final GazeElementType type;
  final bool snappable;

  /// Dwell time override of this element in ms. `null` = none: the dwell time of [dwellGroup] applies (see `GazeInteractiveState.dwellFor`).
  final int? dwellMs;

  /// Which persisted dwell time applies when [dwellMs] is null.
  final GazeDwellGroup dwellGroup;

  final void Function()? onGazeEnter;
  final void Function()? onGazeLeave;
  final void Function(Offset)? onGaze;
  final void Function()? onScroll;
  final void Function()? onFixation;

  /// Last known global paint bounds, kept fresh by `GazeBoundsReporter` whenever
  /// this element lays out or paints. The gaze hit-test loop reads this instead
  /// of recomputing paint bounds from the render tree for every registered
  /// element on every gaze sample. `null` until first measured (the hit-test
  /// falls back to recomputing in that case).
  Rect? cachedBounds;

  /// Programmatic activation hook: triggers the element's tap action exactly
  /// like a completed gaze selection would, bypassing the gaze animation and
  /// the `gazeInteractive` gate. Set by the owning widget (e.g. the button
  /// selection animation); used by external drivers such as snap-to-item.
  void Function()? onActivate;
}

final class GazeSelectableData extends GazeElementData {
  GazeSelectableData({
    required super.key,
    required super.route,
    required super.onGazeEnter,
    required super.onGazeLeave,
    required super.snappable,
    super.dwellMs,
    super.dwellGroup,
  }) : super(type: GazeElementType.selectable);
}

final class GazeScrollableData extends GazeElementData {
  GazeScrollableData({required super.key, required super.route, required super.onGazeEnter, required super.onGazeLeave, super.snappable = false})
    : super(type: GazeElementType.scrollable);
}

final class GazePointerData extends GazeElementData {
  GazePointerData({required super.key, required super.onGaze, super.onFixation}) : super(type: GazeElementType.pointer);
  Function(Offset, Size)? onPointerMove;
  void Function()? onIdle;

  /// Whether the route the pointer view sits on is still active; null = always. A popped route is no longer active while its exit transition
  /// still runs, so its pointer stops receiving the gaze at once (see `GazeInteractiveState`).
  bool Function()? isOnActiveRoute;
}
