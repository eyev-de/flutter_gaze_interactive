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

/// Two characters on top of each other on a key: the first at the bottom, the second on top (shown alone while shift is active).
class KeyboardKeyStackedString extends StatelessWidget {
  /// Creates the stacked characters of [characters] on a key of [backgroundColor].
  KeyboardKeyStackedString({super.key, required this.characters, required this.backgroundColor, this.shift = false, this.textStyle, this.disabled = false});

  /// Whether shift is active: shows only the top character.
  final bool shift;

  /// The characters to stack: the first at the bottom, the second on top.
  final List<String> characters;

  /// Style of the characters; its font size scales the stacked default sizes.
  final TextStyle? textStyle;

  /// Color of the key, decides the color of the characters.
  final Color backgroundColor;

  /// Whether the key is disabled: the characters use [GazeTheme.disabledContent].
  final bool disabled;

  /// Font size of the top character before scaling (the bottom one is slightly larger).
  final double defaultFontSize = 17;

  @override
  Widget build(BuildContext context) {
    final theme = GazeTheme.of(context);
    final textColor = disabled ? theme.disabledContent : backgroundColor.onColor(theme: theme);
    final top = characters.length >= 2 ? characters[1] : '';
    final bottom = characters.first;
    // Scale the stacked defaults relative to the user-chosen key font size so
    // these keys grow/shrink in sync with the regular keys while keeping their
    // proportions (bottom character slightly larger).
    final scale = (textStyle?.fontSize ?? gazeInteractiveDefaultKeyboardFontSize) / gazeInteractiveDefaultKeyboardFontSize;
    final topTextStyle = TextStyle(fontSize: defaultFontSize * scale, color: textColor.background, fontWeight: FontWeight.bold);
    final bottomTextStyle = TextStyle(fontSize: (defaultFontSize + 3) * scale, color: textColor, fontWeight: FontWeight.bold);
    final shiftTextStyle = TextStyle(fontSize: defaultFontSize * scale, color: textColor, fontWeight: FontWeight.bold);
    return _KeyboardKeyStacked(
      shift: shift,
      topWidget: DefaultTextStyle.merge(style: topTextStyle, child: Text(top)),
      bottomWidget: DefaultTextStyle.merge(style: bottomTextStyle, child: Text(bottom)),
      shiftWidget: DefaultTextStyle.merge(style: shiftTextStyle, child: Text(top)),
    );
  }
}

/// Two [Text] widgets on top of each other on a key: the first at the bottom, the second on top (shown alone while shift is active).
class KeyboardKeyStackedText extends StatelessWidget {
  /// Creates the stacked [texts] on a key of [backgroundColor].
  KeyboardKeyStackedText({super.key, required this.backgroundColor, required this.texts, this.shift = false, this.textStyle, this.disabled = false});

  /// Whether shift is active: shows only the top text.
  final bool shift;

  /// The texts to stack: the first at the bottom, the second on top.
  final List<Text> texts;

  /// Style of the texts; its font size scales the stacked default sizes.
  final TextStyle? textStyle;

  /// Color of the key, decides the color of the texts.
  final Color backgroundColor;

  /// Whether the key is disabled: the texts use [GazeTheme.disabledContent].
  final bool disabled;

  /// Font size of the top text before scaling (the bottom one is slightly larger).
  final double defaultFontSize = 18;

  @override
  Widget build(BuildContext context) {
    final theme = GazeTheme.of(context);
    final textColor = disabled ? theme.disabledContent : backgroundColor.onColor(theme: theme);
    final top = texts.length >= 2 ? texts[1] : Container();
    final bottom = texts.first;
    // Scale the stacked defaults relative to the user-chosen key font size so
    // these keys grow/shrink in sync with the regular keys while keeping their
    // proportions (bottom character slightly larger).
    final scale = (textStyle?.fontSize ?? gazeInteractiveDefaultKeyboardFontSize) / gazeInteractiveDefaultKeyboardFontSize;
    final topTextStyle = TextStyle(fontSize: defaultFontSize * scale, color: textColor.background, fontWeight: FontWeight.bold);
    final bottomTextStyle = TextStyle(fontSize: (defaultFontSize + 3) * scale, color: textColor, fontWeight: FontWeight.bold);
    final shiftTextStyle = TextStyle(fontSize: defaultFontSize * scale, color: textColor, fontWeight: FontWeight.bold);
    return _KeyboardKeyStacked(
      shift: shift,
      topWidget: DefaultTextStyle.merge(style: topTextStyle, child: top),
      bottomWidget: DefaultTextStyle.merge(style: bottomTextStyle, child: bottom),
      shiftWidget: DefaultTextStyle.merge(style: shiftTextStyle, child: top),
    );
  }
}

/// Two icons on top of each other on a key: the first at the bottom, the second on top (shown alone while shift is active).
class KeyboardKeyStackedIcon extends StatelessWidget {
  /// Creates the stacked [icons].
  const KeyboardKeyStackedIcon({super.key, required this.icons, this.shift = false, this.size, this.color});

  /// Whether shift is active: shows only the top icon.
  final bool shift;

  /// The icons to stack: the first at the bottom, the second on top.
  final List<IconData> icons;

  /// Size of the icons; `null` = the icon theme size.
  final double? size;

  /// Color of the icons; `null` = the icon theme color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final top = icons.length >= 2 ? Icon(icons[1], size: size, color: color) : Container();
    return _KeyboardKeyStacked(
      shift: shift,
      topWidget: top,
      bottomWidget: Icon(icons.first, size: size, color: color),
      shiftWidget: top,
    );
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
