//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_color_contrast.dart';
import '../../theme/gaze_theme.dart';
import '../gaze_keyboard_state.dart';
import '../layouts/gaze_keyboard_platform_type.enum.dart';
import '../layouts/gaze_keyboard_type.enum.dart';
import 'gaze_key_stacked.dart';
import 'gaze_key_type.enum.dart';
import 'gaze_key_variant.dart';

/// The characters a shifted key turns into upper case.
final gazeKeyShiftableCharacters = RegExp(r'^[a-zA-Zäöü]+$');

/// The content (text, icon, stacked characters) drawn inside a key.
///
/// Cells without anything to draw are detected up front with [isBlank], so the key can render a plain spacer instead.
class GazeKeyContent extends StatelessWidget {
  /// Creates the content of a key from the key's [content] and its current state and sizes.
  const GazeKeyContent({
    super.key,
    required this.content,
    required this.shift,
    required this.keyboardState,
    required this.signs,
    required this.type,
    required this.stacked,
    required this.backgroundColor,
    required this.disabled,
    required this.fontSize,
    required this.iconSize,
  });

  /// What the key shows: a [String], an [IconData] or a list of variants (see [gazeKeyVariant]).
  final Object content;

  /// Whether the shifted variant is shown.
  final bool shift;

  /// The keyboard the key belongs to.
  final GazeKeyboardState keyboardState;

  /// Whether the signs variant is shown.
  final bool signs;

  /// The special function of the key.
  final GazeKeyType type;

  /// Whether a list content is drawn as stacked characters (ignored in the signs state).
  final bool stacked;

  /// The tile color the content is drawn on.
  final Color backgroundColor;

  /// Whether the key is disabled (drawn in the disabled content color).
  final bool disabled;

  /// Size of the characters.
  final double fontSize;

  /// Size of the icons.
  final double iconSize;

  /// Whether a key with this state has nothing to draw: it is a spacer cell that takes its space but renders no button.
  ///
  /// A list content is blank when its chosen variant is an empty string or an empty [Text] (stacked lists never are), a [String] or an [IconData]
  /// never is, and any other content is blank.
  static bool isBlank({required Object content, required bool shift, required bool signs, required bool stacked, required GazeKeyboardState keyboardState}) {
    switch (content) {
      case final List<dynamic> list:
        if (stacked && !signs) return false;
        final variant = _variant(list: list, shift: shift, signs: signs, keyboardState: keyboardState);
        return (variant is String && variant.isEmpty) || (variant is Text && (variant.data?.isEmpty ?? true));
      case String():
      case IconData():
        return false;
      default:
        return true;
    }
  }

  /// The variant of a list [content] that is shown: the mobile layouts pick by shift and signs, all others by shift only.
  static dynamic _variant({required List<dynamic> list, required bool shift, required bool signs, required GazeKeyboardState keyboardState}) {
    final mobile = keyboardState.keyboardPlatformType == GazeKeyboardPlatformType.mobile && keyboardState.type != GazeKeyboardType.speak;
    return mobile ? gazeKeyVariant(list: list, signs: signs, shift: shift) : list[shift ? 1 : 0];
  }

  @override
  Widget build(BuildContext context) {
    final gazeTheme = GazeTheme.of(context);
    final signColor = disabled ? gazeTheme.disabledContent : backgroundColor.onColor(theme: gazeTheme);
    final textStyle = TextStyle(fontSize: fontSize, color: signColor);
    switch (content) {
      case final List<dynamic> list:
        if (stacked && !signs) {
          return _GazeKeyStacked(
            characters: list,
            textStyle: textStyle,
            shift: shift,
            backgroundColor: backgroundColor,
            iconSize: iconSize,
            disabled: disabled,
            iconColor: signColor,
          );
        }
        final variant = _variant(list: list, shift: shift, signs: signs, keyboardState: keyboardState);
        if (variant is String) {
          if (variant.isEmpty) return const SizedBox.shrink();
          return Center(
            child: DefaultTextStyle.merge(style: textStyle, child: Text(variant)),
          );
        }
        if (variant is Text) {
          if (variant.data?.isEmpty ?? true) return const SizedBox.shrink();
          return Center(
            child: DefaultTextStyle.merge(style: textStyle, child: variant),
          );
        }
        return _SpaceOut(
          child: Icon(variant as IconData, color: signColor, size: iconSize),
        );
      case final String str:
        final switchTo = shift && str.length == 1 && gazeKeyShiftableCharacters.hasMatch(str);
        final label = type == GazeKeyType.enter ? GazeStrings.of(context).enterKey : str;
        // Scales a label that is wider than its key (the one-unit wide Enter key of the editor) down instead of overflowing.
        return _SpaceOut(
          // Flexible: the row of _SpaceOut would give the label unbounded width.
          child: Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(switchTo ? label.toUpperCase() : label, style: textStyle),
            ),
          ),
        );
      case final IconData icon:
        return _SpaceOut(
          child: Icon(icon, color: signColor, size: iconSize),
        );
      default:
        // This is just blank space
        return const SizedBox.shrink();
    }
  }
}

class _GazeKeyStacked extends StatelessWidget {
  const _GazeKeyStacked({
    required this.characters,
    required this.textStyle,
    required this.backgroundColor,
    required this.iconSize,
    required this.disabled,
    required this.iconColor,
    this.shift = false,
  });

  final List<dynamic> characters;
  final TextStyle textStyle;
  final bool shift;
  final Color backgroundColor;
  final double iconSize;
  final bool disabled;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    if (characters.isEmpty) return const SizedBox.shrink();
    if (characters.first is String) {
      return KeyboardKeyStackedString(
        characters: characters as List<String>,
        shift: shift,
        backgroundColor: backgroundColor,
        textStyle: textStyle,
        disabled: disabled,
      );
    }
    if (characters.first is Text) {
      return KeyboardKeyStackedText(
        texts: List<Text>.from(characters),
        shift: shift,
        backgroundColor: backgroundColor,
        textStyle: textStyle,
        disabled: disabled,
      );
    }
    if (characters.first is IconData) return KeyboardKeyStackedIcon(icons: characters as List<IconData>, shift: shift, size: iconSize, color: iconColor);
    return const SizedBox.shrink();
  }
}

class _SpaceOut extends StatelessWidget {
  const _SpaceOut({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [child]),
      ],
    );
  }
}
