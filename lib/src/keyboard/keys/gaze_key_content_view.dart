//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_color_contrast.dart';
import '../../theme/gaze_theme.dart';
import 'gaze_key_content.model.dart';
import 'gaze_key_stacked.dart';
import 'gaze_key_type.enum.dart';

/// The characters a shifted key turns into upper case.
final gazeKeyShiftableCharacters = RegExp(r'^[a-zA-Zäöü]+$');

/// The content (text, icon, stacked characters) drawn inside a key.
///
/// Cells without anything to draw are detected up front with [GazeKeyContent.isBlankFor], so the key can render a plain spacer instead.
class GazeKeyContentView extends StatelessWidget {
  /// Creates the view of a key's [content] for its current state and sizes.
  const GazeKeyContentView({
    super.key,
    required this.content,
    required this.shift,
    required this.signs,
    required this.type,
    required this.backgroundColor,
    required this.disabled,
    required this.fontSize,
    required this.iconSize,
  });

  /// What the key shows.
  final GazeKeyContent content;

  /// Whether the shifted label is shown.
  final bool shift;

  /// Whether the signs label is shown.
  final bool signs;

  /// The special function of the key.
  final GazeKeyType type;

  /// The tile color the content is drawn on.
  final Color backgroundColor;

  /// Whether the key is disabled (drawn in the disabled content color).
  final bool disabled;

  /// Size of the characters.
  final double fontSize;

  /// Size of the icons.
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final gazeTheme = GazeTheme.of(context);
    final signColor = disabled ? gazeTheme.disabledContent : backgroundColor.onColor(theme: gazeTheme);
    final textStyle = TextStyle(fontSize: fontSize, color: signColor);
    final content = this.content;
    if (content is GazeKeyVariants && content.stacked && !signs) {
      return GazeKeyStacked(
        bottom: content.normal,
        top: content.shift,
        shift: shift,
        backgroundColor: backgroundColor,
        textStyle: textStyle,
        iconSize: iconSize,
        disabled: disabled,
      );
    }
    switch (content.labelFor(shift: shift, signs: signs)) {
      case GazeKeyText(:final text):
        if (text.isEmpty) return const SizedBox.shrink();
        if (content is GazeKeyVariants) {
          return Center(
            child: DefaultTextStyle.merge(style: textStyle, child: Text(text)),
          );
        }
        final switchTo = shift && text.length == 1 && gazeKeyShiftableCharacters.hasMatch(text);
        final shown = type == GazeKeyType.enter ? GazeStrings.of(context).enterKey : text;
        // Scales a label that is wider than its key (the one-unit wide Enter key of the editor) down instead of overflowing.
        return _SpaceOut(
          // Flexible: the row of _SpaceOut would give the label unbounded width.
          child: Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(switchTo ? shown.toUpperCase() : shown, style: textStyle),
            ),
          ),
        );
      case GazeKeyIcon(:final icon):
        return _SpaceOut(
          child: Icon(icon, color: signColor, size: iconSize),
        );
    }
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
