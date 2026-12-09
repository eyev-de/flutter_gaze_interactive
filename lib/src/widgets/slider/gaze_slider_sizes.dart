//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Sizes of a `GazeSlider`: the steps and the label inside them.
@immutable
class GazeSliderSizes {
  /// Creates the sizes; [stepSize] is the height of a step (the diameter for circles).
  const GazeSliderSizes({this.stepSize = 56, this.stepWidthFactor = 1, this.labelFontSize = 12, this.selectedLabelFontSize = 15, this.selectedIconSize = 28});

  /// The selected step is painted this much larger than its box (paint only).
  static const double selectedScale = 1.2;

  /// Minimum gap between two steps of a vertical slider.
  static const double verticalGap = 6;

  /// Distance between the ends of the main axis and the first / last step for steps of [stepSize]: the room for the scaled selected step.
  /// Captions that line up with the first or last step are inset by this much.
  static double edgeInsetFor(double stepSize) => stepSize * (selectedScale - 1) / 2;

  /// Height of a step (the diameter for circles).
  final double stepSize;

  /// Width of a step relative to its height: 1 = circles, larger = pills.
  final double stepWidthFactor;

  /// Font size of the label inside an unselected step.
  final double labelFontSize;

  /// Font size of the label inside the selected step.
  final double selectedLabelFontSize;

  /// Icon size inside the selected step.
  final double selectedIconSize;

  /// Width of a step.
  double get stepWidth => stepSize * stepWidthFactor;

  /// [edgeInsetFor] this step size.
  double get edgeInset => edgeInsetFor(stepSize);

  /// The same sizes with a smaller step size so that [count] steps and their gaps fit into [height] (never larger than [stepSize]).
  GazeSliderSizes fitToHeight(double height, int count) {
    final fitted = (height - (count - 1) * verticalGap) / (count + (selectedScale - 1));
    return copyWith(stepSize: math.max(0, math.min(stepSize, fitted)));
  }

  /// A copy with the given fields replaced.
  GazeSliderSizes copyWith({double? stepSize, double? stepWidthFactor, double? labelFontSize, double? selectedLabelFontSize, double? selectedIconSize}) =>
      GazeSliderSizes(
        stepSize: stepSize ?? this.stepSize,
        stepWidthFactor: stepWidthFactor ?? this.stepWidthFactor,
        labelFontSize: labelFontSize ?? this.labelFontSize,
        selectedLabelFontSize: selectedLabelFontSize ?? this.selectedLabelFontSize,
        selectedIconSize: selectedIconSize ?? this.selectedIconSize,
      );
}
