//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math' as math;
import 'dart:ui';

/// Euclidean distance from [p] to the nearest edge of [r]; 0 when [p] is inside or on the edge.
///
/// Port of the overlay's `distanceToRectEdge` (snap_filters.dart).
double distanceToRectEdge(Offset p, Rect r) {
  final dx = p.dx < r.left ? r.left - p.dx : (p.dx > r.right ? p.dx - r.right : 0.0);
  final dy = p.dy < r.top ? r.top - p.dy : (p.dy > r.bottom ? p.dy - r.bottom : 0.0);
  if (dx == 0 && dy == 0) return 0;
  return math.sqrt(dx * dx + dy * dy);
}

/// Intersection over union of [a] and [b], 0 for disjoint (or merely touching) rects and for degenerate rects.
///
/// Port of the overlay's `_intersectionOverUnion` (snap_rearm.dart, snap.provider.dart).
double rectIntersectionOverUnion(Rect a, Rect b) {
  final inter = a.intersect(b);
  if (inter.width <= 0 || inter.height <= 0) return 0;
  final interArea = inter.width * inter.height;
  final union = a.width * a.height + b.width * b.height - interArea;
  return union <= 0 ? 0 : interArea / union;
}
