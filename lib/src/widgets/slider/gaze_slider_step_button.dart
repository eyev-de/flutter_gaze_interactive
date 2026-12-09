//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../button/gaze_button.dart';
import 'gaze_slider_colors.dart';
import 'gaze_slider_sizes.dart';
import 'gaze_slider_step.dart';

/// One step of a `GazeSlider`: a round (or pill shaped) `GazeButton` that is a snap target. The selected step is drawn larger.
class GazeSliderStepButton extends StatelessWidget {
  /// Creates the button of [step]; tapping or gazing at it calls [onSelected].
  const GazeSliderStepButton({
    super.key,
    required this.route,
    required this.step,
    required this.colors,
    required this.sizes,
    required this.duration,
    required this.isCurrentValue,
    required this.onSelected,
    required this.content,
  });

  /// The route the snap target belongs to.
  final String route;

  /// The step this button stands for.
  final GazeSliderStep step;

  /// The colors of the slider.
  final GazeSliderColors colors;

  /// The sizes of the slider.
  final GazeSliderSizes sizes;

  /// Duration of the color and scale animations.
  final Duration duration;

  /// Whether the slider's value is exactly this step's value: such a step is not activatable.
  final bool isCurrentValue;

  /// Called when the step is activated.
  final VoidCallback onSelected;

  /// The widget inside the step.
  final Widget content;

  @override
  Widget build(BuildContext context) {
    final stepColors = colors.of(step);
    final selected = step.isSelected;
    final label = IconTheme.merge(
      data: IconThemeData(color: stepColors.label, size: selected ? sizes.selectedIconSize : null),
      child: DefaultTextStyle.merge(
        // Built without the theme style's own color: a color here would override the adaptive foreground (the label color stays null while enabled).
        style: TextStyle(
          fontFamily: Theme.of(context).primaryTextTheme.bodySmall?.fontFamily,
          letterSpacing: Theme.of(context).primaryTextTheme.bodySmall?.letterSpacing,
          fontSize: selected ? sizes.selectedLabelFontSize : sizes.labelFontSize,
          fontWeight: selected ? FontWeight.w700 : null,
          color: stepColors.label,
        ),
        child: content,
      ),
    );
    // Fill and outline live in the GazeButton itself (not in a decorated parent): a border would inset the button and with it the snap box, which
    // must sit exactly on the visible circle edge.
    return AnimatedScale(
      scale: selected ? GazeSliderSizes.selectedScale : 1,
      duration: duration,
      child: SizedBox(
        width: sizes.stepWidth,
        height: sizes.stepSize,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: stepColors.fill),
          duration: duration,
          builder: (context, fill, child) => TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: stepColors.outline),
            duration: duration,
            builder: (context, outline, child) => GazeButton(
              // Never null: GazeButton dims the color (and the outline) to 30% without onTap. Inactive steps are not gaze interactive.
              onTap: isCurrentValue || !step.enabled ? () {} : onSelected,
              color: fill ?? stepColors.fill,
              properties: GazeButtonProperties(
                route: route,
                innerPadding: EdgeInsets.zero,
                gazeInteractive: step.enabled && !isCurrentValue,
                borderRadius: BorderRadius.circular(sizes.stepSize / 2),
                borderColor: outline ?? stepColors.outline,
                borderWidth: 2,
                adaptiveForeground: true,
                text: label,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
