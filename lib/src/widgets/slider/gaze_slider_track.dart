//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import 'gaze_slider_colors.dart';

/// The bar behind the steps; the filled part animates to [progress] (0 - 1).
class GazeSliderTrack extends StatelessWidget {
  /// Creates the track.
  const GazeSliderTrack({super.key, required this.progress, required this.colors, required this.duration});

  /// How much of the track is filled, 0 - 1.
  final double progress;

  /// The colors of the slider.
  final GazeSliderColors colors;

  /// Duration of the fill animation.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress),
      duration: duration,
      builder: (context, value, child) => LinearProgressIndicator(
        minHeight: 10,
        borderRadius: BorderRadius.circular(5),
        value: value,
        valueColor: AlwaysStoppedAnimation<Color>(colors.trackProgress),
        backgroundColor: colors.trackBackground,
      ),
    );
  }
}
