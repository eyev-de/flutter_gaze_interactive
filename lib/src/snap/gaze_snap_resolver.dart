//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'gaze_snap_geometry.dart';
import 'gaze_snap_target.dart';

/// The target a gaze point resolved to, plus how far the point was from it.
@immutable
class GazeSnapCandidate {
  /// Creates a candidate.
  const GazeSnapCandidate({required this.target, required this.distance});

  /// The resolved target.
  final GazeSnapTarget target;

  /// Distance from the gaze point to the target's bounds; 0 when the point is inside.
  final double distance;

  /// Whether the gaze point is inside the target (a direct hit).
  bool get isContained => distance == 0;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GazeSnapCandidate && other.target == target && other.distance == distance;

  @override
  int get hashCode => Object.hash(target, distance);
}

/// Picks the snap candidate for a gaze point. Pure and side-effect free, so it can be swapped (the Android overlay has its own
/// capture-margin resolver).
// ignore: one_member_abstracts, a swappable strategy interface (the Android overlay plugs in its own capture resolver).
abstract interface class GazeSnapResolver {
  /// The best candidate for [gaze] among [targets], or null when nothing is close enough. [heldId] is the id of the currently held
  /// target (null when none) for resolvers with held-target hysteresis.
  GazeSnapCandidate? resolve(Offset gaze, List<GazeSnapTarget> targets, {String? heldId});
}

/// Resolves by rectangle containment, then by edge distance, tier by tier.
///
/// Targets are grouped by [GazeSnapTarget.priority]; the tiers are tried from the highest to the lowest and the first tier that
/// yields a candidate wins. Within a tier:
/// 1. containment first: the containing target with the smallest area wins (the most specific one, first one on a tie);
/// 2. otherwise the target with the smallest edge distance that is strictly below [maxRadius].
///
/// This reproduces "overlay targets first" plus the fork's `SnapResolver` (containment, then nearest within a radius).
class GazeRectSnapResolver implements GazeSnapResolver {
  /// Creates a resolver with the capture radius [maxRadius] (0 = containment only).
  const GazeRectSnapResolver({this.maxRadius = 0});

  /// Maximum edge distance a target may be from the gaze and still be a nearest candidate. 0 means containment only.
  final double maxRadius;

  @override
  GazeSnapCandidate? resolve(Offset gaze, List<GazeSnapTarget> targets, {String? heldId}) {
    if (targets.isEmpty) return null;
    final tiers = <int>{for (final t in targets) t.priority}.toList()..sort((a, b) => b.compareTo(a));
    for (final tier in tiers) {
      GazeSnapTarget? containing;
      var containingArea = double.infinity;
      GazeSnapTarget? nearest;
      var nearestDistance = maxRadius;
      for (final t in targets) {
        if (t.priority != tier) continue;
        final d = distanceToRectEdge(gaze, t.bounds);
        if (d == 0) {
          final area = t.bounds.width * t.bounds.height;
          if (area < containingArea) {
            containing = t;
            containingArea = area;
          }
        } else if (d < nearestDistance) {
          nearest = t;
          nearestDistance = d;
        }
      }
      if (containing != null) return GazeSnapCandidate(target: containing, distance: 0);
      if (nearest != null) return GazeSnapCandidate(target: nearest, distance: nearestDistance);
    }
    return null;
  }
}
