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

  /// The off state of a switch: a clear warm color, so off reads as a state and not as disabled (grey).
  static const Color off = Color(0xFFFF7A6B);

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

  /// Default accent of the keyboard: a warm amber, clearly apart from the teal [accent] of the UI, so the keyboard does not melt into the page.
  static const Color keyboardAccent = Color(0xFFFFB300);

  /// The accents offered for the keyboard keys (first is the default): amber, sky, blue, violet, orchid, green.
  ///
  /// None is red or pink, so the delete color (red family) always stands out. Sky (hue ~200) sits between the UI teal [accent] (174) and blue
  /// (~228), at least 25 degrees from both. Orchid (hue ~305) sits between violet (261) and the red range, over 25 degrees away from every other
  /// accent and from the teal, and is clearly purple-magenta, not pink.
  static const List<Color> keyboardAccents = [keyboardAccent, Color(0xFF40BFFF), Color(0xFF5C7CFF), Color(0xFFB388FF), Color(0xFFE06BE0), Color(0xFF8BC34A)];

  /// Dark content on a light [color], light content on a dark one.
  static Color onColor(Color color) => color.computeLuminance() > 0.5 ? const Color(0xFF1A1200) : Colors.white;

  /// The colors of the library widgets (keyboard, slider, date picker, scroll indicators) in the example look.
  static const GazeTheme gazeTheme = GazeTheme(
    accent: accent,
    surface: background,
    onSurface: text,
    disabledContent: textMuted,
    panel: surface,
    destructive: Color(0xFFE5484D),
    disabledButton: surface,
    scrollIndicator: text,
    scrollIndicatorIcon: textMuted,
    scrollIndicatorActiveIcon: background,
  );

  /// Minimum hue distance (degrees) between the accent and any delete option.
  static const double _destructiveMinHueGap = 30;

  /// Minimum WCAG contrast between a delete option and the better of its two content colors (light [text] or near-black).
  static const double _destructiveMinContrast = 4.5;

  static const Color _darkContent = Color(0xFF111111);

  /// Three delete colors that take their character from [accent] (first is the default); always red family (hue about 340..15).
  ///
  /// - Saturation and lightness follow the accent (clamped to a usable range): a bright amber gets bright reds, a pastel violet softer, lighter
  ///   raspberry tones, a muted green muted brick reds.
  /// - The hue leans toward the accent side: warm accents (amber, yellow) get warmer reds (about 1..11), cool accents (blue, violet, cyan, orchid)
  ///   cooler crimson / raspberry (about 342..354), greens a classic red (about 354..6).
  /// - The three options differ in hue by a few degrees and in lightness / saturation (default, lighter and softer, deeper).
  /// - Every option is at least [_destructiveMinHueGap] degrees from [accent] in hue and has a contrast of at least [_destructiveMinContrast]
  ///   to the better of the light and the dark content color, so the label stays readable (the lightness is raised until it does).
  ///
  /// The colors are quantized to 8-bit ARGB, so they compare equal to `Color(color.toARGB32())`.
  static List<Color> destructiveOptions(Color accent) {
    final hsl = HSLColor.fromColor(accent);
    final hue = hsl.hue;
    // Hue of the default red: warm accents (yellow to orange and the red side of magenta), greens, and cool accents.
    final leanHue = (hue <= 70 || hue >= 330) ? 6.0 : (hue <= 170 ? 0.0 : 348.0);
    final saturation = hsl.saturation.clamp(0.4, 0.9);
    final lightness = hsl.lightness.clamp(0.45, 0.70);
    // (hue offset, saturation offset, lightness offset): default, lighter and softer, deeper.
    const variants = [(0.0, 0.0, 0.0), (5.0, -0.15, 0.08), (-5.0, 0.0, -0.12)];
    return [
      for (final (dHue, dSat, dLight) in variants)
        _legibleDestructive(_awayFrom(hue, (leanHue + dHue + 360) % 360), (saturation + dSat).clamp(0.3, 1.0), (lightness + dLight).clamp(0.3, 0.8)),
    ];
  }

  /// [hue] pushed (to the side it already is on) until it is [_destructiveMinHueGap] degrees from [accentHue].
  static double _awayFrom(double accentHue, double hue) {
    final signed = (hue - accentHue + 540) % 360 - 180;
    if (signed.abs() >= _destructiveMinHueGap) return hue;
    return (accentHue + (signed >= 0 ? _destructiveMinHueGap : -_destructiveMinHueGap) + 360) % 360;
  }

  /// The color in HSL with the lightness raised in small steps until [_destructiveMinContrast] holds with the better content color.
  static Color _legibleDestructive(double hue, double saturation, double lightness) {
    var color = Color(HSLColor.fromAHSL(1, hue, saturation, lightness).toColor().toARGB32());
    for (var l = lightness; l < 0.95; l += 0.01) {
      color = Color(HSLColor.fromAHSL(1, hue, saturation, l).toColor().toARGB32());
      if (_bestContentContrast(color) >= _destructiveMinContrast) break;
    }
    return color;
  }

  /// The higher WCAG contrast of [color] to the light content ([text]) and the dark content.
  static double _bestContentContrast(Color color) {
    double contrast(Color other) {
      final a = color.computeLuminance();
      final b = other.computeLuminance();
      return (a > b ? a + 0.05 : b + 0.05) / (a > b ? b + 0.05 : a + 0.05);
    }

    final light = contrast(text);
    final dark = contrast(_darkContent);
    return light > dark ? light : dark;
  }

  /// Three muted, dark backgrounds for disabled keys and buttons (first is the default): [accent] at 8 % and 20 % over the [background], and the
  /// neutral grey [surface].
  ///
  /// All are clearly darker and less saturated than a normal key (the accent at 40 % over the background), so a disabled key reads as "off".
  static List<Color> disabledOptions(Color accent) => [
    for (final alpha in const [0.08, 0.20]) Color(Color.alphaBlend(accent.withValues(alpha: alpha), background).toARGB32()),
    surface,
  ];

  /// The content color (icon, label) of a disabled key on [background]: [textMuted] at 70 % over it, so it stays readable (about 4:1 to 6:1) but
  /// looks dimmed and takes a slight tint from a tinted background.
  static Color disabledContentOn(Color background) => Color.alphaBlend(textMuted.withValues(alpha: 0.7), background);

  /// [gazeTheme] with the keys of the keyboard in [accent] and the chosen [destructive] / [disabled] colors (defaults: the first derived options).
  ///
  /// The content colors on the keys are picked by the library for contrast; normal keys use a faded [accent]. Build it through `keyboardGazeThemeProvider` in the example
  /// so the real keyboard and the previews share one theme.
  static GazeTheme keyboardGazeTheme(Color accent, {Color? destructive, Color? disabled}) {
    final disabledBackground = disabled ?? disabledOptions(accent).first;
    return gazeTheme.copyWith(
      accent: accent,
      destructive: destructive ?? destructiveOptions(accent).first,
      disabledButton: disabledBackground,
      disabledContent: disabledContentOn(disabledBackground),
    );
  }

  /// The Material theme of the example app; the [GazeTheme] extension colors the keyboard in [keyboardAccent] (or is [keyboardTheme] when given).
  ///
  /// Pages put the teal [gazeTheme] back over their content (see `GazePage`), so only the keyboards, which open as dialogs, use [keyboardAccent].
  static ThemeData data({Color keyboardAccent = ExampleTheme.keyboardAccent, GazeTheme? keyboardTheme}) {
    final base = ThemeData.dark();
    return base.copyWith(
      scaffoldBackgroundColor: background,
      canvasColor: background,
      primaryColor: accent,
      colorScheme: const ColorScheme.dark(primary: accent, onPrimary: onAccent, secondary: accent, onSecondary: onAccent, surface: surface, onSurface: text),
      extensions: [keyboardTheme ?? keyboardGazeTheme(keyboardAccent)],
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
