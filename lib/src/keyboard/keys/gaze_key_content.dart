//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../core/extensions.dart';
import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../gaze_keyboard_state.dart';
import '../layouts/keyboard_platform_type.enum.dart';
import '../layouts/keyboard_type.enum.dart';
import 'gaze_key_stacked.dart';
import 'gaze_key_type.enum.dart';
import 'gaze_key_variant.dart';

/// The characters a shifted key turns into upper case.
final gazeKeyShiftableCharacters = RegExp(r'^[a-zA-Zäöü]+$');

/// Draws the content (text, icon, stacked characters) of a key; an empty [Container] stands for a blank cell.
Widget buildGazeKeyContent(
  BuildContext context, {
  required Object content,
  required bool shift,
  required GazeKeyboardState keyboardState,
  required bool signs,
  required GazeKeyType type,
  required bool stacked,
  required Color backgroundColor,
  required bool disabled,
  required double fontSize,
  required double iconSize,
}) {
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
      final cntnt = (keyboardState.keyboardPlatformType == KeyboardPlatformType.mobile && keyboardState.type != KeyboardType.speak)
          ? gazeKeyVariant(list: list, signs: signs, shift: shift)
          : list[shift ? 1 : 0];
      if (cntnt is String) {
        if (cntnt.isEmpty) return Container();
        return Center(
          child: DefaultTextStyle.merge(style: textStyle, child: Text(cntnt)),
        );
      }
      if (cntnt is Text) {
        if (cntnt.data?.isEmpty ?? true) return Container();
        return Center(
          child: DefaultTextStyle.merge(style: textStyle, child: cntnt),
        );
      }
      return _SpaceOut(
        child: Icon(cntnt as IconData, color: signColor, size: iconSize),
      );
    case final String str:
      final switchTo = shift && str.length == 1 && gazeKeyShiftableCharacters.hasMatch(content);
      final label = type == GazeKeyType.enter ? GazeStrings.of(context).enterKey : str;
      return _SpaceOut(child: Text(switchTo ? label.toUpperCase() : label, style: textStyle));
    case final IconData icon:
      return _SpaceOut(
        child: Icon(icon, color: signColor, size: iconSize),
      );
    default:
      // This is just blank space
      return Container();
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
    if (characters.isEmpty) return Container();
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
    return Container();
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
