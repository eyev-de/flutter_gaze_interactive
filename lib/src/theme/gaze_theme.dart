//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import 'gaze_color_contrast.dart';

/// The colors of the gaze widgets (keyboard, utility buttons, delete dialog, date picker, scroll indicators, slider).
///
/// Register it in `ThemeData.extensions`. Without it [GazeTheme.of] derives neutral colors from the ambient `ColorScheme`.
class GazeTheme extends ThemeExtension<GazeTheme> {
  /// Creates a theme from explicit colors.
  const GazeTheme({
    required this.accent,
    required this.surface,
    required this.onSurface,
    required this.disabledContent,
    required this.panel,
    required this.destructive,
    required this.disabledButton,
    required this.scrollIndicator,
    required this.scrollIndicatorIcon,
    required this.scrollIndicatorActiveIcon,
  });

  /// Neutral colors derived from [scheme].
  factory GazeTheme.fromColorScheme(ColorScheme scheme) => GazeTheme(
    accent: scheme.primary,
    surface: scheme.surface,
    onSurface: scheme.onSurface,
    disabledContent: scheme.onSurface.withValues(alpha: 0.5),
    panel: scheme.surfaceContainerHighest,
    destructive: scheme.error,
    disabledButton: Color.alphaBlend(scheme.onSurface.withValues(alpha: 0.08), scheme.surface),
    scrollIndicator: scheme.onSurface,
    scrollIndicatorIcon: scheme.outline,
    scrollIndicatorActiveIcon: scheme.surface,
  );

  /// The theme of [context]: the registered extension, else the colors derived from its `ColorScheme`.
  // ignore: prefer_constructors_over_static_methods
  static GazeTheme of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<GazeTheme>() ?? GazeTheme.fromColorScheme(theme.colorScheme);
  }

  /// The content color (labels, icons) the keyboard uses on [background]: dark on a light and light on a dark background, picked by WCAG contrast.
  ///
  /// A translucent [background] is blended over [surface] first. Use it for own widgets that should match the keyboard.
  Color contentOn(Color background) => background.onColor(theme: this);

  /// Accent of the keyboard: special keys, submit button, mail completions, confirm button.
  final Color accent;

  /// Background of the keyboard and the delete dialog.
  final Color surface;

  /// Content (icons, text) on [surface].
  final Color onSurface;

  /// Icons and text of disabled buttons.
  final Color disabledContent;

  /// Background of raised panels such as the date picker.
  final Color panel;

  /// Delete buttons.
  final Color destructive;

  /// Background of a disabled utility button.
  final Color disabledButton;

  /// Tint of the arrows of a scrollable (drawn with a state dependent opacity).
  final Color scrollIndicator;

  /// Arrow color while the scroll indicator is visible.
  final Color scrollIndicatorIcon;

  /// Arrow color while the scroll indicator is active.
  final Color scrollIndicatorActiveIcon;

  @override
  GazeTheme copyWith({
    Color? accent,
    Color? surface,
    Color? onSurface,
    Color? disabledContent,
    Color? panel,
    Color? destructive,
    Color? disabledButton,
    Color? scrollIndicator,
    Color? scrollIndicatorIcon,
    Color? scrollIndicatorActiveIcon,
  }) => GazeTheme(
    accent: accent ?? this.accent,
    surface: surface ?? this.surface,
    onSurface: onSurface ?? this.onSurface,
    disabledContent: disabledContent ?? this.disabledContent,
    panel: panel ?? this.panel,
    destructive: destructive ?? this.destructive,
    disabledButton: disabledButton ?? this.disabledButton,
    scrollIndicator: scrollIndicator ?? this.scrollIndicator,
    scrollIndicatorIcon: scrollIndicatorIcon ?? this.scrollIndicatorIcon,
    scrollIndicatorActiveIcon: scrollIndicatorActiveIcon ?? this.scrollIndicatorActiveIcon,
  );

  @override
  GazeTheme lerp(GazeTheme? other, double t) {
    if (other == null) return this;
    return GazeTheme(
      accent: Color.lerp(accent, other.accent, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      disabledContent: Color.lerp(disabledContent, other.disabledContent, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      disabledButton: Color.lerp(disabledButton, other.disabledButton, t)!,
      scrollIndicator: Color.lerp(scrollIndicator, other.scrollIndicator, t)!,
      scrollIndicatorIcon: Color.lerp(scrollIndicatorIcon, other.scrollIndicatorIcon, t)!,
      scrollIndicatorActiveIcon: Color.lerp(scrollIndicatorActiveIcon, other.scrollIndicatorActiveIcon, t)!,
    );
  }
}
