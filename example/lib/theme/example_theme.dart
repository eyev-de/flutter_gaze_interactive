//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:gaze_interactive/api.dart';

/// The one theme of the example: a dark background, one accent, one surface color for buttons and cards, one text scale and shared radii / spacing.
///
/// Widgets read these values (directly or through `Theme.of(context)`) instead of hard-coding `Colors.*`.
abstract final class ExampleTheme {
  // Colors.
  static const Color background = Color(0xFF10141C);
  static const Color surface = Color(0xFF212A38);
  static const Color accent = Color(0xFF2EC4B6);
  static const Color onAccent = Color(0xFF06211E);
  static const Color text = Color(0xFFF2F5F8);
  static const Color textMuted = Color(0xFF9AA5B4);
  static const Color connected = accent;

  // Shape and spacing.
  static const double radius = 16;
  static const BorderRadius borderRadius = BorderRadius.all(Radius.circular(radius));
  static const double spaceS = 8;
  static const double spaceM = 16;
  static const double spaceL = 24;

  // Text scale.
  static const TextStyle pageTitle = TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: text);
  static const TextStyle sectionTitle = TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: text);
  static const TextStyle itemTitle = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: text);
  static const TextStyle body = TextStyle(fontSize: 18, color: text);
  static const TextStyle caption = TextStyle(fontSize: 15, color: textMuted);

  /// Label of a button on a [surface] (or [accent] when [selected]).
  static TextStyle buttonLabel({bool selected = false}) => TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: selected ? onAccent : text);

  /// The colors of the library widgets (keyboard, slider, date picker, scroll indicators) in the example look.
  static const GazeTheme gazeTheme = GazeTheme(
    accent: accent,
    onAccent: onAccent,
    surface: background,
    onSurface: text,
    disabledContent: textMuted,
    panel: surface,
    destructive: Color(0xFFE5484D),
    onDestructive: text,
    disabledButton: surface,
    scrollIndicator: text,
    scrollIndicatorIcon: textMuted,
    scrollIndicatorActiveIcon: background,
  );

  /// The Material theme of the example app.
  static ThemeData get data {
    final base = ThemeData.dark();
    return base.copyWith(
      scaffoldBackgroundColor: background,
      canvasColor: background,
      primaryColor: accent,
      colorScheme: const ColorScheme.dark(primary: accent, onPrimary: onAccent, secondary: accent, onSecondary: onAccent, surface: surface, onSurface: text),
      extensions: const [gazeTheme],
      dialogTheme: const DialogThemeData(backgroundColor: background),
      textTheme: base.textTheme.copyWith(
        headlineMedium: pageTitle,
        titleLarge: sectionTitle,
        titleMedium: itemTitle,
        bodyMedium: body,
        labelMedium: caption,
        labelSmall: caption,
      ),
      primaryTextTheme: const TextTheme(displayLarge: TextStyle(fontSize: 30, color: text)),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.all(20),
        border: const OutlineInputBorder(borderSide: BorderSide.none, borderRadius: borderRadius),
      ),
    );
  }
}
