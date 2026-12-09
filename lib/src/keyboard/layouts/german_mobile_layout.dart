//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/gaze_platform.dart';
import '../gaze_keyboard_state.dart';
import '../keys/gaze_key.dart';
import '../keys/gaze_key_content.model.dart';
import '../keys/gaze_key_type.enum.dart';
import 'gaze_keyboard_row_span.dart';
import 'gaze_keyboard_type.enum.dart';

/// The German mobile keys of the keyboard of [state]: a list of rows. The editor keyboard ends in a [GazeKeyboardRowSpan]: its last two rows next to
/// one tall Enter key, with the "ä" at the end of the last row.
List<List<Widget>> germanMobileLayout(GazeKeyboardState state) {
  final editor = state.type == GazeKeyboardType.editor;
  final extendedOrEmail = [GazeKeyboardType.extended, GazeKeyboardType.email].contains(state.type);
  final row1 = <Widget>[
    if (extendedOrEmail) const Spacer(),
    if (editor) GazeKey(content: const GazeKeyIcon(Icons.keyboard_tab_rounded), widthRatio: 2, type: GazeKeyType.tab, keyboardState: state, accent: true),
    GazeKey(content: GazeKeyVariants.chars('q', 'Q', '1', '['), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('w', 'W', '2', ']'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('e', 'E', '3', '{'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('r', 'R', '4', '}'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('t', 'T', '5', '#'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('z', 'Z', '6', '%'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('u', 'U', '7', '^'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('i', 'I', '8', '*'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('o', 'O', '9', '+'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('p', 'P', '0', '='), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('ü', 'Ü', '', ''), keyboardState: state),
  ];
  final row2 = <Widget>[
    GazeKey(
      content: const GazeKeyVariants(
        normal: GazeKeyIcon(CupertinoIcons.shift),
        shift: GazeKeyIcon(CupertinoIcons.shift_fill),
        signs: GazeKeyText('#+='),
        signsShift: GazeKeyIcon(CupertinoIcons.textformat_123),
      ),
      widthRatio: extendedOrEmail ? 1 : 2,
      type: GazeKeyType.shift,
      keyboardState: state,
    ),
    GazeKey(content: GazeKeyVariants.chars('a', 'A', '-', '_'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('s', 'S', '/', r'\'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('d', 'D', ':', '|'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('f', 'F', ';', '~'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('g', 'G', '(', '<'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('h', 'H', ')', '>'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('j', 'J', '€', r'$'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('k', 'K', '&', '£'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('l', 'L', '@', '¥'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('ö', 'Ö', '"', '•'), keyboardState: state),
    // The editor keyboard has its "ä" at the end of row 3: the tall Enter key takes this column.
    if (!editor) GazeKey(content: GazeKeyVariants.chars('ä', 'Ä', '', ''), keyboardState: state),
  ];
  final row3 = <Widget>[
    GazeKey(
      content: GazeKeyVariants.icons(
        CupertinoIcons.textformat_123,
        CupertinoIcons.textformat_123,
        CupertinoIcons.textformat_abc,
        CupertinoIcons.textformat_abc,
      ),
      widthRatio: state.type == GazeKeyboardType.extended ? 1 : 2,
      type: GazeKeyType.signs,
      keyboardState: state,
    ),
    if (state.type == GazeKeyboardType.extended) const Spacer(),
    GazeKey(content: GazeKeyVariants.chars('y', 'Y', '', ''), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('x', 'X', '.', '.'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('c', 'C', ',', ','), keyboardState: state),
    if (state.type != GazeKeyboardType.email) GazeKey(content: const GazeKeyText(' '), widthRatio: 2, keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('v', 'V', '?', '?'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('b', 'B', '!', '!'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('n', 'N', '´', '`'), keyboardState: state),
    GazeKey(content: GazeKeyVariants.chars('m', 'M', '', ''), keyboardState: state),
    if (editor) GazeKey(content: GazeKeyVariants.chars('ä', 'Ä', '', ''), keyboardState: state),
    if (state.type == GazeKeyboardType.email) GazeKey(content: GazeKeyVariants.stackedChars('@', '.', '', ''), accent: true, keyboardState: state),
    if (extendedOrEmail && !GazePlatform.isMacOS && !GazePlatform.isWindows)
      GazeKey(
        content: const GazeKeyIcon(Icons.keyboard_hide),
        widthRatio: state.type == GazeKeyboardType.email ? 1.5 : 1,
        type: GazeKeyType.close,
        keyboardState: state,
      )
    else if (!editor && (GazePlatform.isMacOS || GazePlatform.isWindows))
      const Spacer(),
  ];
  if (editor) {
    return [
      row1,
      [
        GazeKeyboardRowSpan(
          rows: [row2, row3],
          trailing: GazeKey(content: const GazeKeyText('Enter'), type: GazeKeyType.enter, keyboardState: state),
        ),
      ],
    ];
  }
  return [row1, row2, row3];
}
