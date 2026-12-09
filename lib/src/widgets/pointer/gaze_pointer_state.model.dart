//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:freezed_annotation/freezed_annotation.dart';

import 'gaze_pointer_type.enum.dart';

part 'gaze_pointer_state.model.freezed.dart';

/// Configuration of a `GazePointerView`.
@freezed
sealed class GazePointerState with _$GazePointerState {
  factory GazePointerState({
    // type: passive (static circle) or history (trail of past positions)
    @Default(GazePointerType.passive) GazePointerType type,
    // fixed opacity of the pointer (overrides the configured pointer opacity)
    @Default(null) double? absoluteOpacityValue,
    // can leave the view bounds, used for windows on desktop platforms that are partially interactive
    @Default(false) bool canLeaveBounds,
  }) = _GazePointerState;

  GazePointerState._();
}
