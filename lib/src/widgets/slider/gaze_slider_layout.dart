//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import 'gaze_slider_sizes.dart';

/// Lays the [track] and the [steps] of a `GazeSlider` out along [axis].
///
/// Horizontal: the steps in a row, the first on the left. Vertical: the steps in a column with the first at the BOTTOM; [height] is the bounded height
/// of the slider and the widget is as wide as a selected step.
class GazeSliderLayout extends StatelessWidget {
  /// Creates the layout.
  const GazeSliderLayout({super.key, required this.axis, required this.sizes, required this.track, required this.steps, this.height});

  /// Main axis of the slider.
  final Axis axis;

  /// The (already fitted) sizes of the steps.
  final GazeSliderSizes sizes;

  /// The bar behind the steps.
  final Widget track;

  /// The step widgets in value order.
  final List<Widget> steps;

  /// Height of a vertical slider.
  final double? height;

  @override
  Widget build(BuildContext context) {
    // The scaled selected step grows by half the extra scale on each side.
    final inset = sizes.edgeInset;
    if (axis == Axis.vertical) return _vertical(EdgeInsets.symmetric(vertical: inset));
    return _horizontal(EdgeInsets.symmetric(horizontal: inset));
  }

  Widget _horizontal(EdgeInsets padding) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Padding(
            padding: padding,
            child: Column(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [track]),
          ),
        ),
        Padding(
          padding: padding,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: steps),
        ),
      ],
    );
  }

  Widget _vertical(EdgeInsets padding) {
    return SizedBox(width: sizes.stepWidth * GazeSliderSizes.selectedScale, height: height, child: _verticalStack(padding));
  }

  Widget _verticalStack(EdgeInsets padding) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Padding(
            padding: padding,
            // Quarter turn counter-clockwise: the bar fills from the bottom to the top.
            child: Center(child: RotatedBox(quarterTurns: 3, child: track)),
          ),
        ),
        // Fills the stack like the track so the steps are centered on it.
        Positioned.fill(
          child: Padding(
            padding: padding,
            child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, verticalDirection: VerticalDirection.up, children: steps),
          ),
        ),
      ],
    );
  }
}
