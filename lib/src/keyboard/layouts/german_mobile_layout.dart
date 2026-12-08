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
import '../keys/gaze_key_type.enum.dart';
import 'gaze_keyboard_type.enum.dart';

/// The German mobile keys of the keyboard of [state]: a list of rows.
List<List<Widget>> germanMobileLayout(GazeKeyboardState state) {
  return [
    [
      if ([GazeKeyboardType.extended, GazeKeyboardType.email].contains(state.type)) const Spacer(),
      if (state.type == GazeKeyboardType.editor)
        GazeKey(content: Icons.keyboard_tab_rounded, widthRatio: 2, type: GazeKeyType.tab, keyboardState: state, accent: true),
      GazeKey(content: const ['q', 'Q', '1', '['], keyboardState: state),
      GazeKey(content: const ['w', 'W', '2', ']'], keyboardState: state),
      GazeKey(content: const ['e', 'E', '3', '{'], keyboardState: state),
      GazeKey(content: const ['r', 'R', '4', '}'], keyboardState: state),
      GazeKey(content: const ['t', 'T', '5', '#'], keyboardState: state),
      GazeKey(content: const ['z', 'Z', '6', '%'], keyboardState: state),
      GazeKey(content: const ['u', 'U', '7', '^'], keyboardState: state),
      GazeKey(content: const ['i', 'I', '8', '*'], keyboardState: state),
      GazeKey(content: const ['o', 'O', '9', '+'], keyboardState: state),
      GazeKey(content: const ['p', 'P', '0', '='], keyboardState: state),
      GazeKey(content: const ['ü', 'Ü', '', ''], keyboardState: state),
    ],
    [
      GazeKey(
        content: const [CupertinoIcons.shift, CupertinoIcons.shift_fill, '#+=', CupertinoIcons.textformat_123],
        widthRatio: [GazeKeyboardType.extended, GazeKeyboardType.email].contains(state.type) ? 1 : 2,
        type: GazeKeyType.shift,
        keyboardState: state,
      ),
      GazeKey(content: const ['a', 'A', '-', '_'], keyboardState: state),
      GazeKey(content: const ['s', 'S', '/', r'\'], keyboardState: state),
      GazeKey(content: const ['d', 'D', ':', '|'], keyboardState: state),
      GazeKey(content: const ['f', 'F', ';', '~'], keyboardState: state),
      GazeKey(content: const ['g', 'G', '(', '<'], keyboardState: state),
      GazeKey(content: const ['h', 'H', ')', '>'], keyboardState: state),
      GazeKey(content: const ['j', 'J', '€', r'$'], keyboardState: state),
      GazeKey(content: const ['k', 'K', '&', '£'], keyboardState: state),
      GazeKey(content: const ['l', 'L', '@', '¥'], keyboardState: state),
      GazeKey(content: const ['ö', 'Ö', '"', '•'], keyboardState: state),
      GazeKey(content: const ['ä', 'Ä', '', ''], keyboardState: state),
    ],
    [
      GazeKey(
        content: const [CupertinoIcons.textformat_123, CupertinoIcons.textformat_123, CupertinoIcons.textformat_abc, CupertinoIcons.textformat_abc],
        widthRatio: [GazeKeyboardType.extended].contains(state.type) ? 1 : 2,
        type: GazeKeyType.signs,
        keyboardState: state,
      ),
      if (state.type == GazeKeyboardType.extended) const Spacer(),
      GazeKey(content: const ['y', 'Y', '', ''], keyboardState: state),
      GazeKey(content: const ['x', 'X', '.', '.'], keyboardState: state),
      GazeKey(content: const ['c', 'C', ',', ','], keyboardState: state),
      if (state.type != GazeKeyboardType.email) GazeKey(content: ' ', widthRatio: 2, keyboardState: state),
      GazeKey(content: const ['v', 'V', '?', '?'], keyboardState: state),
      GazeKey(content: const ['b', 'B', '!', '!'], keyboardState: state),
      GazeKey(content: const ['n', 'N', '´', '`'], keyboardState: state),
      GazeKey(content: const ['m', 'M', '', ''], keyboardState: state),
      if (state.type == GazeKeyboardType.email) GazeKey(content: const ['@', '.', '', ''], accent: true, keyboardState: state, stacked: true),
      if ([GazeKeyboardType.extended, GazeKeyboardType.email].contains(state.type) && !GazePlatform.isMacOS && !GazePlatform.isWindows)
        GazeKey(content: Icons.keyboard_hide, widthRatio: state.type == GazeKeyboardType.email ? 1.5 : 1, type: GazeKeyType.close, keyboardState: state)
      else if (GazePlatform.isMacOS || GazePlatform.isWindows)
        const Spacer(),
      if (state.type == GazeKeyboardType.editor) GazeKey(content: 'Enter', widthRatio: 2, type: GazeKeyType.enter, keyboardState: state),
    ],
  ];
}
