//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math';

import 'package:flutter/cupertino.dart';

/// Estimates the scroll offset that brings the cursor of a multi-line text field into view.
class GazeKeyboardScrollCalculator {
  /// Creates the calculator; [isZoomed] picks the smaller safety margin at the right edge.
  GazeKeyboardScrollCalculator({
    required this.controller,
    required this.scrollController,
    required this.textStyle,
    required this.textFieldGlobalKey,
    required this.textFieldPadding,
    this.isZoomed = true,
  });

  /// The controller whose text and cursor are measured.
  final TextEditingController controller;

  /// The scroll controller of the text field.
  final ScrollController scrollController;

  /// Style used to lay out the text for measuring.
  final TextStyle textStyle;

  /// Key of the text field, read for its size.
  final GlobalKey textFieldGlobalKey;

  /// Padding inside the text field, subtracted from its size.
  final EdgeInsets textFieldPadding;

  /// Whether the keyboard is shown zoomed, which allows a smaller safety margin at the right edge.
  final bool isZoomed;

  /// The offset to scroll to so the cursor is visible, or null when it already is or nothing can be scrolled yet.
  double? calcScrollOffset() {
    // No scroll view attached (keyboard mid-teardown or the field not laid out yet): nothing to scroll, and reading
    // `offset` would assert.
    if (!scrollController.hasClients || !scrollController.position.hasContentDimensions) return null;
    final double scrollOffset = scrollController.offset;
    final double maxScrollExtent = scrollController.position.maxScrollExtent;

    double? textFieldWidth = textFieldGlobalKey.currentContext?.size?.width;
    double? textFieldHeight = textFieldGlobalKey.currentContext?.size?.height;
    if (textFieldWidth == null || textFieldHeight == null) return null;

    final int cursorOffset = controller.selection.baseOffset;
    // get number of line in which the cursor is currently located
    // for first char in new line we need to add one char (here 's') to calc
    final cursorSpan = TextSpan(text: controller.text.substring(0, min(cursorOffset.round(), controller.text.length)), style: textStyle);
    final cursorTp = TextPainter(text: cursorSpan, textDirection: TextDirection.ltr);
    // get total lines of text in text field
    final tp = TextPainter(
      text: TextSpan(text: controller.text, style: textStyle),
      textDirection: TextDirection.ltr,
    );
    // 5 pixel puffer to scroll a little earlier
    final puffer = isZoomed ? 15 : 25;
    // calculate the space the text has in text field - padding
    textFieldWidth = textFieldWidth - (textFieldPadding.left + textFieldPadding.right) - puffer;
    textFieldHeight = textFieldHeight - (textFieldPadding.top + textFieldPadding.bottom);
    // Calculate number of lines to cursor with layout
    cursorTp.layout(maxWidth: textFieldWidth, minWidth: textFieldWidth);
    final lm = cursorTp.computeLineMetrics();
    final numLinesToCursor = lm.length;
    tp.layout(minWidth: textFieldWidth, maxWidth: textFieldWidth);
    final double lineHeight = tp.computeLineMetrics()[0].height;
    // how many lines are hidden because of scrollOffset (the top padding scrolls away first, before any line does)
    final int linesBeforeView = max(0, ((scrollOffset - textFieldPadding.top) / lineHeight).ceil());
    // how many lines fit into text field view on any scroll positions
    final double linesInView = textFieldHeight / lineHeight;
    // Cursor in view do nothing
    if (numLinesToCursor > linesBeforeView && numLinesToCursor <= linesInView + linesBeforeView) return null;

    // scroll to cursor on the bottom of view
    final double ret = (numLinesToCursor * lineHeight) - textFieldHeight;
    // The line count is an estimate (deliberately narrower layout width, plain text style), so near the end of the text the
    // target can exceed the real content height. Animating past maxScrollExtent lets iOS' bouncing physics rubber-band the
    // whole text up and back on every keystroke - clamp to the real range and skip scrolls that would not move anything.
    final double target = ret.clamp(0.0, maxScrollExtent).toDouble();
    if ((target - scrollOffset).abs() < 0.5) return null;
    return target;
  }
}
