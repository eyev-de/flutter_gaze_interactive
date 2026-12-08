//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui' show Rect;

import 'package:flutter/painting.dart' show Axis;

/// An edge strip of a scrollable area in which a gaze scrolls: where it is and how fast the gaze scrolls inside it.
class GazeScrollZone {
  const GazeScrollZone._(this.rect, this.axis, this.atStart);

  /// The strip at the start of [axis] (top for vertical, left for horizontal), [fraction] of the [bounds] extent deep.
  factory GazeScrollZone.start(Rect bounds, Axis axis, double fraction) {
    final rect = axis == Axis.vertical
        ? Rect.fromLTRB(bounds.left, bounds.top, bounds.right, bounds.top + bounds.height * fraction)
        : Rect.fromLTRB(bounds.left, bounds.top, bounds.left + bounds.width * fraction, bounds.bottom);
    return GazeScrollZone._(rect, axis, true);
  }

  /// The strip at the end of [axis] (bottom for vertical, right for horizontal), [fraction] of the [bounds] extent deep.
  factory GazeScrollZone.end(Rect bounds, Axis axis, double fraction) {
    final rect = axis == Axis.vertical
        ? Rect.fromLTRB(bounds.left, bounds.bottom - bounds.height * fraction, bounds.right, bounds.bottom)
        : Rect.fromLTRB(bounds.right - bounds.width * fraction, bounds.top, bounds.right, bounds.bottom);
    return GazeScrollZone._(rect, axis, false);
  }

  /// The strip in global coordinates.
  final Rect rect;

  /// The scroll axis the strip lies on.
  final Axis axis;

  /// Whether the strip is at the start (top / left) of the axis, else at its end (bottom / right).
  final bool atStart;

  /// Whether the [gaze] rect touches the strip.
  bool overlaps(Rect gaze) => rect.overlaps(gaze);

  /// The scroll amount for a [gaze] inside the strip: its depth from the inner edge (0) to the outer edge (1) times [maxSpeed].
  ///
  /// The depth is measured at the gaze edge nearest the outer edge of the strip ([outerEdge], the default) or at the opposite one.
  double speed(Rect gaze, double maxSpeed, {bool outerEdge = true}) {
    final vertical = axis == Axis.vertical;
    final extent = vertical ? rect.height : rect.width;
    final double depth;
    if (atStart) {
      final gazeEdge = vertical ? (outerEdge ? gaze.top : gaze.bottom) : (outerEdge ? gaze.left : gaze.right);
      depth = ((vertical ? rect.bottom : rect.right) - gazeEdge) / extent;
    } else {
      final gazeEdge = vertical ? (outerEdge ? gaze.bottom : gaze.top) : (outerEdge ? gaze.right : gaze.left);
      depth = (gazeEdge - (vertical ? rect.top : rect.left)) / extent;
    }
    return depth * maxSpeed;
  }
}
