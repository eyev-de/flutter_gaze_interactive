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
    this.reselectable = false,
    this.visualBorderRadius,
  });
  final GlobalKey key;
  final String? route;
  final GazeElementType type;
  final bool snappable;

  /// Dwell time override of this element in ms. `null` = none: the dwell time of [dwellGroup] applies (see `GazeInteractiveState.dwellFor`).
  final int? dwellMs;

  /// Which persisted dwell time applies when [dwellMs] is null.
  final GazeDwellGroup dwellGroup;

  /// Keyboard-key style repeat for the snap engine: while the gaze stays on the element it fires again and again, each time after a shorter dwell
  /// (see the reselection acceleration setting). Only read for selectables.
  final bool reselectable;

  /// Corner radii of the element's visual shape, or null when unknown. The snap highlight follows it (concentric around the element). Only read for
  /// selectables.
  final BorderRadius? visualBorderRadius;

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
  /// like a completed gaze selection would, bypassing the `gazeInteractive`
  /// gate. Set by the owning widget (e.g. the button selection animation);
  /// called by the in-app snap runtime when a dwell completes and by external
  /// drivers such as the Skyle overlay snap.
  void Function()? onActivate;
}

final class GazeSelectableData extends GazeElementData {
  GazeSelectableData({
    required super.key,
    required super.route,
    super.onGazeEnter,
    super.onGazeLeave,
    required super.snappable,
    super.dwellMs,
    super.dwellGroup,
    super.reselectable,
    super.visualBorderRadius,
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

  /// Whether this view draws the in-app snap highlight (ring and box) when it is the topmost one that does: the library's own `GazePointerView` sets
  /// it (not while it is built invisible), a custom pointer page leaves it false and keeps drawing its own pointer.
  bool drawsSnapHighlight = false;

  /// Whether the view sits outside any route (an app-level overlay above the navigator). Such a view paints above every page and dialog, so it is
  /// preferred for drawing the snap highlight (see `GazeInteractiveState.isSnapHighlightOwner`).
  bool isAppLevel = false;
}
