//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show BorderRadius;

/// One element the gaze can snap onto, described purely by geometry and timing (no widgets, no platform nodes).
///
/// The snap engine (`GazeSnapEngine`) is fed a fresh list of targets on every gaze sample; targets are identified by [id] across
/// samples. Units of [bounds] are whatever the caller uses for the gaze (logical px in-app, gaze space in the overlay).
@immutable
class GazeSnapTarget {
  /// Creates a snap target.
  const GazeSnapTarget({
    required this.id,
    required this.bounds,
    required this.dwellMs,
    this.group,
    this.priority = 0,
    this.reselectable = false,
    this.matchKey,
    this.borderRadius,
  });

  /// Identity of the target across gaze samples. A held target is refreshed (bounds, dwell) by finding its [id] in the new list.
  final String id;

  /// The target's rectangle in gaze units. Containment and edge distance are measured against it, and the pinned gaze is its center.
  final Rect bounds;

  /// How long the gaze has to stay on the target before it fires, in milliseconds.
  final int dwellMs;

  /// Optional group the target belongs to (the overlay uses the window type). Two bounds only count as "the same spot" when their
  /// groups are equal, see `isSameSnapSpot`.
  final Object? group;

  /// Resolution tier. Higher tiers are resolved first and win as soon as they produce any candidate (overlay menu / keyboard targets
  /// beat OS nodes). A switch from a lower to a higher tier also skips the "clearly closer" margin.
  final int priority;

  /// Keyboard-key style repeat: after a fire while the gaze stays on the target, the next dwell starts immediately (no recovery wait)
  /// and may be shortened by the engine's reselection acceleration.
  final bool reselectable;

  /// Optional identity used to migrate a held dwell when the [id] vanished (for example because it embeds the bounds): a new target
  /// with the same non-null [matchKey] and strongly overlapping bounds takes over the dwell. Null disables migration for this target.
  final String? matchKey;

  /// Corner radii of the element's visual shape, or null when the shape is unknown. Not used by the engine itself (resolution is by [bounds]); it is
  /// carried through so the snap visuals can draw a highlight that follows the element's shape. Only the radii are stored (`BorderRadius` comes from
  /// `package:flutter/painting.dart`, no widgets), the caller clamps them to the element size.
  final BorderRadius? borderRadius;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GazeSnapTarget &&
          other.id == id &&
          other.bounds == bounds &&
          other.dwellMs == dwellMs &&
          other.group == group &&
          other.priority == priority &&
          other.reselectable == reselectable &&
          other.matchKey == matchKey &&
          other.borderRadius == borderRadius;

  @override
  int get hashCode => Object.hash(id, bounds, dwellMs, group, priority, reselectable, matchKey, borderRadius);

  @override
  String toString() => 'GazeSnapTarget($id, $bounds, dwellMs: $dwellMs, priority: $priority)';
}
