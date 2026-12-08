//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../layouts/gaze_keyboard_type.enum.dart';
import 'gaze_text_graphemes.extension.dart';

/// The text edits of the gaze keys, the utility buttons and the hardware keys.
extension GazeTextEdits on TextEditingController {
  /// Inserts [value] at the caret, replacing the selected range if there is one. With [smartPunctuation] (the gaze keys)
  /// a `.`, `!` or `?` trims the whitespace before it and pushes a space after it; a hardware keyboard passes false,
  /// because there the user types every space themselves (`3.5`, `www.example.com`).
  void insert(String value, GazeKeyboardType type, List<TextInputFormatter> inputFormatters, {bool smartPunctuation = true}) {
    final currentText = text;
    final sel = selection;

    // Setting `text` resets the selection to offset -1. Doing so as a separate
    // statement from updating the selection left the controller briefly in an
    // invalid state and fired two change notifications per keystroke; under
    // rapid input the next keypress could run while the selection was still -1,
    // making `substring(0, -1)` throw and silently dropping the character.
    //
    // Resolve a safe caret first: when there is no valid selection (offset -1,
    // e.g. right after the text was set programmatically) treat the caret as
    // the end of the text so we append instead of throwing.
    final bool collapsed = !sel.isValid || sel.isCollapsed;
    final int caret = sel.isValid
        ? (sel.base.affinity == TextAffinity.downstream ? sel.baseOffset : sel.extentOffset).clamp(0, currentText.length)
        : currentText.length;
    final int rangeEnd = sel.isValid
        ? (sel.base.affinity == TextAffinity.upstream ? sel.baseOffset : sel.extentOffset).clamp(0, currentText.length)
        : currentText.length;

    String newText;
    int caretAfter;
    if (currentText.isEmpty) {
      newText = value;
      caretAfter = value.length;
    } else if (collapsed) {
      String before = currentText.substring(0, caret);
      String after = currentText.substring(caret, currentText.length);
      // Trim if . ! ? is inserted
      if (smartPunctuation && (value == '.' || value == '!' || value == '?')) {
        before = before.trim();
        if (type != GazeKeyboardType.email) {
          after = ' $after';
        }
      }
      newText = before + value + after;
      caretAfter = before.length + value.length;
    } else {
      // A backward selection (base after extent, e.g. made with Shift+Left on a hardware keyboard) gives caret > rangeEnd:
      // replace the ordered range, replaceRange would throw on the reversed one.
      final from = min(caret, rangeEnd);
      final to = max(caret, rangeEnd);
      final start = (from == to ? graphemeBefore(from) : from).clamp(0, currentText.length);
      newText = currentText.replaceRange(start, to, value);
      caretAfter = start + value.length;
    }

    if (inputFormatters.isNotEmpty) {
      newText = inputFormatters.fold(newText, (v, formatter) => formatter.formatEditUpdate(TextEditingValue(text: v), TextEditingValue(text: v)).text);
    }

    // Single atomic update: one notification, one rebuild, and never a transient
    // selection == -1 between setting the text and the selection.
    this.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: min(caretAfter, newText.length)),
    );
  }

  /// Deletes the highlighted range, or the single character before the caret
  /// when the selection is collapsed. Mirrors a hardware Backspace key.
  void backspace(List<TextInputFormatter> inputFormatters) {
    final currentText = text;
    if (currentText.isEmpty) return;
    final sel = selection;

    final int start;
    final int end;
    if (sel.isValid && !sel.isCollapsed) {
      // Delete the highlighted range.
      start = sel.start;
      end = sel.end;
    } else {
      // Collapsed (or no) selection: delete the char before the caret. When the
      // selection is invalid (-1) treat the caret as the end of the text.
      final caret = sel.isValid ? sel.baseOffset.clamp(0, currentText.length) : currentText.length;
      if (caret <= 0) return;
      // One grapheme cluster, not one UTF-16 code unit: an emoji is a surrogate pair (more with skin tones and ZWJ
      // sequences), and `caret - 1` left half of it behind - a string that is no longer well-formed UTF-16, which every
      // text layout of the field then threw on, frame after frame (measured 2026-09-14, WhatsApp compose keyboard).
      start = graphemeBefore(caret);
      end = caret;
    }

    var newText = currentText.replaceRange(start, end, '');
    if (inputFormatters.isNotEmpty) {
      newText = inputFormatters.fold(newText, (v, formatter) => formatter.formatEditUpdate(TextEditingValue(text: v), TextEditingValue(text: v)).text);
    }
    value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: min(start, newText.length)),
    );
  }

  /// Deletes the highlighted range, or the grapheme cluster after the caret when the selection is collapsed. Mirrors a
  /// hardware Delete (forward delete) key.
  void deleteForward(List<TextInputFormatter> inputFormatters) {
    final currentText = text;
    if (currentText.isEmpty) return;
    final sel = selection;
    final int start;
    final int end;
    if (sel.isValid && !sel.isCollapsed) {
      start = sel.start;
      end = sel.end;
    } else {
      if (!sel.isValid) return;
      start = sel.baseOffset.clamp(0, currentText.length);
      end = graphemeAfter(start);
      if (end <= start) return;
    }
    var newText = currentText.replaceRange(start, end, '');
    if (inputFormatters.isNotEmpty) {
      newText = inputFormatters.fold(newText, (v, formatter) => formatter.formatEditUpdate(TextEditingValue(text: v), TextEditingValue(text: v)).text);
    }
    value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: min(start, newText.length)),
    );
  }

  /// Inserts the clipboard text at the cursor, or over the selection with [selecting], after running it through [inputFormatters].
  Future<void> paste(List<TextInputFormatter> inputFormatters, {bool selecting = false}) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain) ?? const ClipboardData(text: '');
    String pasteText = data.text ?? '';
    if (inputFormatters.isNotEmpty) {
      pasteText = inputFormatters.fold(
        text,
        (value, formatter) => formatter.formatEditUpdate(TextEditingValue(text: value), TextEditingValue(text: value)).text,
      );
    }
    if (selecting) {
      final start = selection.start;
      text = text.replaceRange(start, selection.end, pasteText);
      selection = TextSelection.fromPosition(TextPosition(offset: start + pasteText.length));
    } else {
      final cursorPosition = selection.baseOffset;
      text = text.replaceRange(cursorPosition, cursorPosition, pasteText);
      selection = TextSelection.fromPosition(TextPosition(offset: cursorPosition + pasteText.length));
    }
  }

  /// Cuts the selection to the clipboard, or the whole text when nothing is selected.
  void cut() {
    String cutText = text;
    if (!selection.isCollapsed) {
      // Ordered range: a backward selection (base after extent) made substring/replaceRange throw.
      final startIndex = selection.start;
      final endIndex = selection.end;
      cutText = text.substring(startIndex, endIndex);
      text = text.replaceRange(startIndex, endIndex, '');
      selection = TextSelection.fromPosition(TextPosition(offset: startIndex));
    } else {
      text = '';
    }
    Clipboard.setData(ClipboardData(text: cutText));
  }

  /// Copies the selection to the clipboard, or the whole text when nothing is selected.
  void copy() {
    String copyText = text;
    if (!selection.isCollapsed) {
      // Ordered range: a backward selection (base after extent) made substring/replaceRange throw.
      final startIndex = selection.start;
      final endIndex = selection.end;
      copyText = text.substring(startIndex, endIndex);
    }
    Clipboard.setData(ClipboardData(text: copyText));
  }
}
