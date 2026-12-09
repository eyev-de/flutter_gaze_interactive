//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import '../../theme/gaze_theme.dart';
import 'gaze_slider_step.dart';

/// Fill, outline and label color of one step.
@immutable
class GazeSliderStepColors {
  /// Creates the colors; a null [label] keeps the adaptive foreground of the step.
  const GazeSliderStepColors({required this.fill, required this.outline, this.label});

  /// Background of the step.
  final Color fill;

  /// Outline of the step (transparent when the step needs none, so nothing jumps).
  final Color outline;

  /// Explicit label color; null = adaptive (readable on the animated fill).
  final Color? label;
}

/// The colors of a `GazeSlider`, derived from the [GazeTheme]: the accent for the track and the steps, the content color for the selected step.
@immutable
class GazeSliderColors {
  /// Creates the colors of [theme]; a disabled slider gets dimmed colors.
  const GazeSliderColors(this.theme, {required this.enabled});

  /// The theme the colors come from.
  final GazeTheme theme;

  /// Whether the slider reacts to gaze and taps.
  final bool enabled;

  /// The filled part of the track.
  Color get trackProgress => theme.accent.withValues(alpha: enabled ? 0.55 : 0.12);

  /// The unfilled part of the track.
  Color get trackBackground => theme.accent.withValues(alpha: enabled ? 0.15 : 0.05);

  /// The colors of [step]: the selected one is filled with the content color, reached ones with the accent, the others are outlined.
  GazeSliderStepColors of(GazeSliderStep step) {
    final transparentOutline = theme.accent.withValues(alpha: 0);
    if (!enabled) {
      final fill = step.isSelected ? theme.onSurface.withValues(alpha: 0.3) : theme.accent.withValues(alpha: 0.10);
      return GazeSliderStepColors(
        fill: Color.alphaBlend(fill, theme.surface),
        outline: transparentOutline,
        label: theme.onSurface.withValues(alpha: step.isSelected ? 0.5 : 0.3),
      );
    }
    if (step.isSelected) return GazeSliderStepColors(fill: theme.onSurface, outline: transparentOutline);
    if (step.isReached) return GazeSliderStepColors(fill: theme.accent, outline: transparentOutline);
    // Unreached steps are opaque outlined buttons: the track must not show through and they must read as selectable.
    return GazeSliderStepColors(fill: Color.alphaBlend(theme.accent.withValues(alpha: 0.08), theme.surface), outline: theme.accent);
  }
}
