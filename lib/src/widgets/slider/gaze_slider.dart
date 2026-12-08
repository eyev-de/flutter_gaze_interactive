//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/gaze_platform.dart';
import '../../theme/gaze_theme.dart';
import 'gaze_slider_colors.dart';
import 'gaze_slider_layout.dart';
import 'gaze_slider_sizes.dart';
import 'gaze_slider_step.dart';
import 'gaze_slider_step_button.dart';
import 'gaze_slider_track.dart';

/// Builds the content (icon, text) shown inside a step.
typedef GazeSliderStepBuilder = Widget Function(BuildContext context, GazeSliderStep step);

/// A slider with discrete steps. Every step is a round snap target: gaze it (or tap it) to select it.
///
/// The selected step is the one nearest to [value], so a value outside [values] or between two steps selects the closest one. A step whose value equals
/// [value] is not activatable; any other step calls [onChanged] with its value. The colors come from the [GazeTheme].
///
/// With a [defaultValue] the step of that value marks where the default lies: while [value] differs from it, that step shows a reset icon instead of its
/// label (selecting it resets the slider); while [value] is the default it is the selected step and shows its normal label.
class GazeSlider extends StatelessWidget {
  /// Creates a slider over [values] (in step order; the first step is on the left, respectively at the bottom of a vertical slider).
  const GazeSlider({
    super.key,
    required this.route,
    required this.values,
    required this.value,
    required this.onChanged,
    this.stepBuilder,
    this.defaultValue,
    this.enabled = true,
    this.axis = Axis.horizontal,
    this.sizes = const GazeSliderSizes(),
    this.animationDuration = const Duration(milliseconds: 500),
  }) : assert(values.length > 0, 'A slider needs at least one step.');

  /// Creates a slider with a step for every [step]-th value from [min] to [max].
  GazeSlider.range({
    super.key,
    required this.route,
    required int min,
    required int max,
    int step = 1,
    required this.value,
    required this.onChanged,
    this.stepBuilder,
    this.defaultValue,
    this.enabled = true,
    this.axis = Axis.horizontal,
    this.sizes = const GazeSliderSizes(),
    this.animationDuration = const Duration(milliseconds: 500),
  }) : assert(step > 0 && max >= min, 'Needs a positive step and max >= min.'),
       values = [for (var v = min; v <= max; v += step) v];

  /// The route the steps belong to.
  final String route;

  /// The value of every step, in step order.
  final List<int> values;

  /// The current value; it need not be one of [values].
  final int value;

  /// Called with the value of the step that was activated.
  final ValueChanged<int> onChanged;

  /// Builds the content of a step; null = an empty step.
  final GazeSliderStepBuilder? stepBuilder;

  /// The value of the default step, which has to be one of [values]; null (the default) = the slider has no default marker.
  ///
  /// While [value] differs from it, the step of this value shows a reset icon instead of its label. Asserts in debug when it is not one of [values];
  /// in release such a default is ignored.
  final int? defaultValue;

  /// Whether the slider reacts to gaze and taps. A disabled slider is drawn dimmed.
  final bool enabled;

  /// [Axis.horizontal]: steps in a row. [Axis.vertical]: steps in a column, first value at the bottom; the parent must give a bounded height and the
  /// step size shrinks until all steps fit.
  final Axis axis;

  /// The sizes of the steps and their labels.
  final GazeSliderSizes sizes;

  /// Duration of the color, scale and track animations.
  final Duration animationDuration;

  /// Index of the step nearest to [value]; the later one wins a tie.
  int get selectedIndex {
    var best = 0;
    for (var i = 1; i < values.length; i++) {
      if ((values[i] - value).abs() <= (values[best] - value).abs()) best = i;
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    assert(defaultValue == null || values.contains(defaultValue), 'defaultValue has to be one of the values.');
    if (axis == Axis.horizontal) return _SliderBody(slider: this, sizes: sizes);
    return LayoutBuilder(
      builder: (context, constraints) {
        assert(constraints.hasBoundedHeight, 'GazeSlider(axis: Axis.vertical) needs a parent with a bounded height.');
        if (!constraints.hasBoundedHeight) return _SliderBody(slider: this, sizes: sizes);
        return _SliderBody(slider: this, sizes: sizes.fitToHeight(constraints.maxHeight, values.length), height: constraints.maxHeight);
      },
    );
  }
}

/// The track and the steps of [slider], laid out with the (already fitted) [sizes].
class _SliderBody extends StatelessWidget {
  const _SliderBody({required this.slider, required this.sizes, this.height});

  final GazeSlider slider;
  final GazeSliderSizes sizes;
  final double? height;

  /// Whether the step of [value] is the default step that currently shows the reset icon.
  bool _showsReset(int value) =>
      slider.defaultValue != null && slider.values.contains(slider.defaultValue) && value == slider.defaultValue && slider.value != slider.defaultValue;

  @override
  Widget build(BuildContext context) {
    final colors = GazeSliderColors(GazeTheme.of(context), enabled: slider.enabled);
    final values = slider.values;
    final selected = slider.selectedIndex;
    return GazeSliderLayout(
      axis: slider.axis,
      sizes: sizes,
      height: height,
      track: GazeSliderTrack(progress: selected / (values.length > 1 ? values.length - 1 : 1), colors: colors, duration: slider.animationDuration),
      steps: [
        for (var i = 0; i < values.length; i++)
          _SliderStep(
            route: slider.route,
            step: GazeSliderStep(value: values[i], index: i, isSelected: i == selected, isReached: i < selected, enabled: slider.enabled),
            colors: colors,
            sizes: sizes,
            duration: slider.animationDuration,
            isCurrentValue: values[i] == slider.value,
            showsReset: _showsReset(values[i]),
            onChanged: slider.onChanged,
            stepBuilder: slider.stepBuilder,
          ),
      ],
    );
  }
}

/// One step of a [GazeSlider]: a [GazeSliderStepButton] showing the reset icon or the content of the step builder.
class _SliderStep extends StatelessWidget {
  const _SliderStep({
    required this.route,
    required this.step,
    required this.colors,
    required this.sizes,
    required this.duration,
    required this.isCurrentValue,
    required this.showsReset,
    required this.onChanged,
    required this.stepBuilder,
  });

  final String route;
  final GazeSliderStep step;
  final GazeSliderColors colors;
  final GazeSliderSizes sizes;
  final Duration duration;
  final bool isCurrentValue;
  final bool showsReset;
  final ValueChanged<int> onChanged;
  final GazeSliderStepBuilder? stepBuilder;

  /// The reset icon of the current platform.
  static IconData get _resetIcon => GazePlatform.isApple ? CupertinoIcons.arrow_counterclockwise : Icons.restart_alt;

  @override
  Widget build(BuildContext context) {
    return GazeSliderStepButton(
      route: route,
      step: step,
      colors: colors,
      sizes: sizes,
      duration: duration,
      isCurrentValue: isCurrentValue,
      onSelected: () => onChanged(step.value),
      content: showsReset
          ? Icon(_resetIcon, size: math.min(sizes.selectedIconSize, sizes.stepSize * 0.6))
          : stepBuilder?.call(context, step) ?? const SizedBox.shrink(),
    );
  }
}
