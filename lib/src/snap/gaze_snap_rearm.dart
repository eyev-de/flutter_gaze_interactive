//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math' as math;
import 'dart:ui';

import 'gaze_snap_geometry.dart';

/// The last snap dwell that fired: the target, where (its bounds), which group it belonged to and when (atMs, in the caller's clock).
/// Deliberately keeps the geometry as the identity of the spot - see [isSameSnapSpot].
typedef GazeSnapFire = ({String id, Rect bounds, Object? group, int atMs});

/// Minimum intersection-over-union for two bounds to count as the same spot.
const double _sameSpotMinIou = 0.5;

/// Whether a target with [bounds] in [group] is the same spot as the one that fired [last]. Identity by geometry only, never by id
/// or text: ids may embed the bounds and a keyboard relabels its keys right after a press, so the same key reappears under a new id
/// at the same place. Same spot = equal [group] AND (the rects overlap by at least half - IoU >= 0.5 - or each contains the other's
/// center, which also covers a key that grew or shrank a lot around the same center). Adjacent keys fail both.
///
/// Port of the overlay's `isSameSnapSpot` (snap_rearm.dart) with the window type generalised to [group].
bool isSameSnapSpot({required Rect bounds, required Object? group, required GazeSnapFire last}) {
  if (group != last.group) return false;
  if (rectIntersectionOverUnion(bounds, last.bounds) >= _sameSpotMinIou) return true;
  return bounds.contains(last.bounds.center) && last.bounds.contains(bounds.center);
}

/// When the snap dwell of a target that was entered at [enteredAtMs] starts counting, before the blink-freeze compensation is added;
/// null = the target is held and no dwell runs until the gaze leaves it.
/// - no earlier fire, or another spot than [last]: right at entry;
/// - the spot of the last fire with [repeat] on: after [repeatRecoverFactor] of the recovery time [recoverMs] since that fire, never
///   before entry - the dwell then runs in full again;
/// - the spot of the last fire with [repeat] off: null until the gaze left it ([gazeLeftSnapFire] clears [last]).
///
/// Port of the overlay's `snapDwellStartMs`; [repeatRecoverFactor] is the overlay's `snapRepeatRecoverFactor` (0.5).
int? snapDwellStartMs({
  required int enteredAtMs,
  required GazeSnapFire? last,
  required bool sameSpot,
  required bool repeat,
  required int recoverMs,
  double repeatRecoverFactor = 0.5,
}) {
  if (last == null || !sameSpot) return enteredAtMs;
  if (!repeat) return null;
  return math.max(enteredAtMs, last.atMs + (recoverMs * repeatRecoverFactor).round());
}

/// Whether the raw [gaze] is outside the spot of [last] by more than [exitRadius] (the stickiness radius that releases a held snap).
/// The engine's `fireClearSamples` such samples in a row clear the last fire.
///
/// Port of the overlay's `gazeLeftSnapFire`.
bool gazeLeftSnapFire({required Offset gaze, required GazeSnapFire last, required double exitRadius}) => distanceToRectEdge(gaze, last.bounds) > exitRadius;
