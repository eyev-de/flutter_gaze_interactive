//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../core/extensions.dart';
import 'gaze_theme.dart';

/// Dark content color used when [GazeTheme.onSurface] itself is dark.
const Color _darkContent = Color(0xFF111111);

/// Theme-aware contrast helpers for [Color].
extension GazeColorContrastExtension on Color {
  /// The readable content color (label and icon) on this color, a dark one on a light and a light one on a dark background.
  ///
  /// A translucent color is painted over [backgroundColor] first (default: the theme surface), so the content is chosen for what the user actually
  /// sees. Of a dark and a light candidate (taken from [GazeTheme.onSurface] when it fits, else near black / white) the one with the higher WCAG
  /// contrast ratio wins; it depends on the color only, never on a special color of the theme.
  Color onColor({required GazeTheme theme, Color? backgroundColor}) {
    final seen = blendWith(background: backgroundColor ?? theme.surface);
    final surfaceContent = theme.onSurface;
    final surfaceContentIsLight = surfaceContent.computeLuminance() > 0.5;
    final dark = surfaceContentIsLight ? _darkContent : surfaceContent;
    final light = surfaceContentIsLight ? surfaceContent : Colors.white;
    return seen.contrastRatioTo(dark) >= seen.contrastRatioTo(light) ? dark : light;
  }
}
