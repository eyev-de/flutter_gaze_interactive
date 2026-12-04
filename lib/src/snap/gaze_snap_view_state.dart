//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

/// What the pointer view draws of the in-app snap: the snapped element, the raw gaze, the dwell progress and the fire counter. All coordinates are
/// global.
@immutable
class GazeSnapViewState {
  /// Creates a view state; the default is "nothing snapped".
  const GazeSnapViewState({this.targetRect, this.rawGaze = Offset.zero, this.progress = 0, this.fireTick = 0, this.targetBorderRadius});

  /// Global bounds of the snapped element (its visual box, not the gaze hit area), or null while nothing is snapped.
  final Rect? targetRect;

  /// The real (unsnapped) gaze point in global coordinates, clamped to the screen like the hit test point.
  final Offset rawGaze;

  /// Dwell progress of the snapped element, 0..1.
  final double progress;

  /// Counter that is bumped every time a snap dwell fired.
  final int fireTick;

  /// Corner radii of the snapped element's visual shape, or null when nothing is snapped or the shape is unknown.
  final BorderRadius? targetBorderRadius;

  @override
  bool operator ==(Object other) =>
      other is GazeSnapViewState &&
      other.targetRect == targetRect &&
      other.rawGaze == rawGaze &&
      other.progress == progress &&
      other.fireTick == fireTick &&
      other.targetBorderRadius == targetBorderRadius;

  @override
  int get hashCode => Object.hash(targetRect, rawGaze, progress, fireTick, targetBorderRadius);

  @override
  String toString() => 'GazeSnapViewState($targetRect, gaze: $rawGaze, progress: $progress, fireTick: $fireTick)';
}
