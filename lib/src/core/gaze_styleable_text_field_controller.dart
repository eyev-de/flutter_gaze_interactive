//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

/// A piece of text together with the style it is drawn in.
class GazeTextPartStyleDefinition {
  /// Creates a definition that draws [part] in [style].
  GazeTextPartStyleDefinition({required this.part, required this.style});

  /// The text of this part.
  final String part;

  /// The style [part] is drawn in.
  final TextStyle style;
}

/// An ordered list of [GazeTextPartStyleDefinition]s that together form one styled text.
class GazeTextPartStyleDefinitions {
  /// Creates the collection from [definitionList].
  GazeTextPartStyleDefinitions({required this.definitionList});

  /// The parts in display order.
  final List<GazeTextPartStyleDefinition> definitionList;
}

/// A [TextEditingController] that can draw parts of its text in individual styles.
class GazeStyleableTextFieldController extends TextEditingController {
  /// Creates a controller; [initialTextPartStyles] are the part styles used until [updateStyles] is called (none = plain text).
  GazeStyleableTextFieldController({List<GazeTextPartStyleDefinition>? initialTextPartStyles}) : _textPartStyles = initialTextPartStyles ?? [];
  List<GazeTextPartStyleDefinition> _textPartStyles;

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    if (_textPartStyles.isNotEmpty) {
      final List<InlineSpan> textSpanChildren = <InlineSpan>[];
      for (final textPartStyle in _textPartStyles) {
        _addTextSpan(textSpanChildren, textPartStyle.part, textPartStyle.style);
      }
      return TextSpan(style: style, children: textSpanChildren);
    } else {
      assert(!value.composing.isValid || !withComposing || value.isComposingRangeValid, 'The composing range must be valid when composing is shown.');
      if (!value.isComposingRangeValid || !withComposing) {
        return TextSpan(style: style, text: text);
      }
      final TextStyle composingStyle =
          style?.merge(const TextStyle(decoration: TextDecoration.underline)) ?? const TextStyle(decoration: TextDecoration.underline);
      return TextSpan(
        style: style,
        children: <TextSpan>[
          TextSpan(text: value.composing.textBefore(value.text)),
          TextSpan(style: composingStyle, text: value.composing.textInside(value.text)),
          TextSpan(text: value.composing.textAfter(value.text)),
        ],
      );
    }
  }

  /// Replaces the part styles with [newTextPartStyles] and rebuilds the text.
  void updateStyles(List<GazeTextPartStyleDefinition> newTextPartStyles) {
    _textPartStyles = newTextPartStyles;
    notifyListeners();
  }

  void _addTextSpan(List<InlineSpan> textSpanChildren, String textToBeStyled, TextStyle style) {
    textSpanChildren.add(TextSpan(text: textToBeStyled, style: style));
  }
}
