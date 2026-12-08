//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import 'gaze_dwell_group.enum.dart';
import 'gaze_element_type.enum.dart';

/// What a gaze element registers with `GazeInteractiveState`: its key, route and the callbacks the gaze layer calls.
final class GazeElementData {
  /// Creates element data; [key] identifies the element and its bounds, [route] the page it belongs to (null = every route).
  GazeElementData({
    required this.key,
    this.route,
    this.type = GazeElementType.all,
    this.onGazeEnter,
    this.onGazeLeave,
    this.onGaze,
    this.dwellMs,
    this.dwellGroup = GazeDwellGroup.standard,
    this.reselectable = false,
    this.visualBorderRadius,
  });

  /// Identifies the element and is used to measure its bounds.
  final GlobalKey key;

  /// The route the element belongs to; null = every route.
  final String? route;

  /// What kind of element this is.
  final GazeElementType type;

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

  /// Called when the gaze enters the element (not called for selectables, see `onActivate`).
  final void Function()? onGazeEnter;

  /// Called when the gaze leaves the element.
  final void Function()? onGazeLeave;

  /// Called with every gaze sample while the element is entered.
  final void Function(Offset)? onGaze;

  /// Last known global paint bounds, kept fresh by `GazeBoundsReporter` whenever this element lays out or paints. The gaze layer reads this instead
  /// of measuring the render tree on every gaze sample. `null` until first measured (the readers then measure live).
  Rect? cachedBounds;

  /// Programmatic activation hook: triggers the element's tap action exactly like a completed gaze selection would, bypassing the
  /// `gazeInteractive` gate. Set by the owning widget (e.g. the gaze target); called by the in-app snap runtime when a dwell completes and by
  /// external drivers such as an external snap host.
  void Function()? onActivate;
}

/// A gaze selectable (button, key, ...): driven by the snap runtime and activated through `onActivate`.
final class GazeSelectableData extends GazeElementData {
  /// Creates selectable data.
  GazeSelectableData({required super.key, required super.route, super.dwellMs, super.dwellGroup, super.reselectable, super.visualBorderRadius})
    : super(type: GazeElementType.selectable);
}

/// A gaze scrollable: entered by the hit-test sweep.
final class GazeScrollableData extends GazeElementData {
  /// Creates scrollable data.
  GazeScrollableData({required super.key, required super.route, required super.onGazeEnter, required super.onGazeLeave})
    : super(type: GazeElementType.scrollable);
}

/// A pointer view: receives the gaze and reports the pointer position back through [onPointerMove].
final class GazePointerData extends GazeElementData {
  /// Creates pointer data; [onGaze] receives every gaze sample.
  GazePointerData({required super.key, required super.onGaze}) : super(type: GazeElementType.pointer);

  /// Set by `GazeInteractiveState`: the pointer view calls it with the pointer position and size for every sample.
  Function(Offset, Size)? onPointerMove;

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
