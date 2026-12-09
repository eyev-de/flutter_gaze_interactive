//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../core/extensions.dart';
import '../../theme/gaze_color_contrast.dart';
import '../../theme/gaze_theme.dart';
import '../sizes/gaze_keyboard_size_constants.dart';
import 'gaze_key_content.model.dart';

/// Two labels on top of each other on a key: [bottom] at the bottom, [top] on top (shown alone while shift is active).
class GazeKeyStacked extends StatelessWidget {
  /// Creates the stacked labels on a key of [backgroundColor].
  const GazeKeyStacked({
    super.key,
    required this.bottom,
    required this.top,
    required this.backgroundColor,
    this.shift = false,
    this.textStyle,
    this.iconSize,
    this.disabled = false,
  });

  /// The label at the bottom.
  final GazeKeyLabel bottom;

  /// The label on top.
  final GazeKeyLabel top;

  /// Whether shift is active: shows only the top label.
  final bool shift;

  /// Style of the texts; its font size scales the stacked default sizes.
  final TextStyle? textStyle;

  /// Size of the icons; `null` = the icon theme size.
  final double? iconSize;

  /// Color of the key, decides the color of the labels.
  final Color backgroundColor;

  /// Whether the key is disabled: the labels use [GazeTheme.disabledContent].
  final bool disabled;

  /// Font size of the top text before scaling (the bottom one is slightly larger).
  static const double defaultFontSize = 17;

  @override
  Widget build(BuildContext context) {
    final theme = GazeTheme.of(context);
    final color = disabled ? theme.disabledContent : backgroundColor.onColor(theme: theme);
    // Scale the stacked defaults relative to the user-chosen key font size so
    // these keys grow/shrink in sync with the regular keys while keeping their
    // proportions (bottom character slightly larger).
    final scale = (textStyle?.fontSize ?? gazeInteractiveDefaultKeyboardFontSize) / gazeInteractiveDefaultKeyboardFontSize;
    final topStyle = TextStyle(fontSize: defaultFontSize * scale, color: color.background, fontWeight: FontWeight.bold);
    final bottomStyle = TextStyle(fontSize: (defaultFontSize + 3) * scale, color: color, fontWeight: FontWeight.bold);
    final shiftStyle = TextStyle(fontSize: defaultFontSize * scale, color: color, fontWeight: FontWeight.bold);
    return _KeyboardKeyStacked(
      shift: shift,
      topWidget: _StackedLabel(label: top, textStyle: topStyle, iconSize: iconSize, iconColor: color),
      bottomWidget: _StackedLabel(label: bottom, textStyle: bottomStyle, iconSize: iconSize, iconColor: color),
      shiftWidget: _StackedLabel(label: top, textStyle: shiftStyle, iconSize: iconSize, iconColor: color),
    );
  }
}

class _StackedLabel extends StatelessWidget {
  const _StackedLabel({required this.label, required this.textStyle, required this.iconSize, required this.iconColor});

  final GazeKeyLabel label;
  final TextStyle textStyle;
  final double? iconSize;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return switch (label) {
      GazeKeyText(:final text) => DefaultTextStyle.merge(style: textStyle, child: Text(text)),
      GazeKeyIcon(:final icon) => Icon(icon, size: iconSize, color: iconColor),
    };
  }
}

class _KeyboardKeyStacked extends StatelessWidget {
  const _KeyboardKeyStacked({required this.topWidget, required this.bottomWidget, required this.shiftWidget, required this.shift});

  final Widget topWidget;
  final Widget bottomWidget;
  final Widget shiftWidget;
  final bool shift;

  @override
  Widget build(BuildContext context) {
    // Wrap the content in a scale-down FittedBox so the two stacked characters
    // always fit inside the key box. The auto font size is budgeted for two
    // lines (see GazeKeyboardKeySizing.optimalStackedFontSize), but the
    // FittedBox is the hard guarantee against overflow for any font size /
    // key dimensions (incl. user-configured sizes on small keys).
    if (shift) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: FittedBox(fit: BoxFit.scaleDown, child: shiftWidget),
        ),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [topWidget, const SizedBox(height: 4), bottomWidget],
          ),
        ),
      ),
    );
  }
}
