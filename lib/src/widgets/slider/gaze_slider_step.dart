//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';

/// One discrete step of a `GazeSlider`, handed to the step content builder.
@immutable
class GazeSliderStep {
  /// Creates a step description.
  const GazeSliderStep({required this.value, required this.index, required this.isSelected, required this.isReached, required this.enabled});

  /// The value this step stands for.
  final int value;

  /// Position of the step in the value list.
  final int index;

  /// Whether this step is the one nearest to the slider's current value.
  final bool isSelected;

  /// Whether the step lies before the selected one (its part of the track is filled).
  final bool isReached;

  /// Whether the slider reacts to gaze and taps.
  final bool enabled;
}
