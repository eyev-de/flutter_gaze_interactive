//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../core/gaze_platform.dart';
import '../gaze_keyboard_state.dart';
import '../keys/gaze_key.dart';
import '../keys/gaze_key_type.enum.dart';
import 'gaze_keyboard_type.enum.dart';

/// The German desktop keys of the keyboard of [state]: a list of rows.
List<List<Widget>> germanDesktopLayout(GazeKeyboardState state) {
  return [
    [
      GazeKey(content: const ['^', '°'], keyboardState: state),
      GazeKey(content: const ['1', '!'], keyboardState: state),
      GazeKey(content: const ['2', '"'], keyboardState: state),
      GazeKey(content: const ['3', '@'], keyboardState: state),
      GazeKey(content: const ['4', r'$'], keyboardState: state),
      GazeKey(content: const ['5', '%'], keyboardState: state),
      GazeKey(content: const ['6', '&'], keyboardState: state),
      GazeKey(content: const ['7', '/'], keyboardState: state),
      GazeKey(content: const ['8', '('], keyboardState: state),
      GazeKey(content: const ['9', ')'], keyboardState: state),
      GazeKey(content: const ['0', '='], keyboardState: state),
      GazeKey(content: const ['ß', '?'], keyboardState: state),
    ],
    [
      GazeKey(content: Icons.keyboard_tab_rounded, type: GazeKeyType.tab, keyboardState: state),
      GazeKey(content: 'q', keyboardState: state),
      GazeKey(content: 'w', keyboardState: state),
      GazeKey(content: 'e', keyboardState: state),
      GazeKey(content: 'r', keyboardState: state),
      GazeKey(content: 't', keyboardState: state),
      GazeKey(content: 'z', keyboardState: state),
      GazeKey(content: 'u', keyboardState: state),
      GazeKey(content: 'i', keyboardState: state),
      GazeKey(content: 'o', keyboardState: state),
      GazeKey(content: 'p', keyboardState: state),
      GazeKey(content: 'ü', keyboardState: state),
      GazeKey(content: const ['+', '*'], keyboardState: state),
      GazeKey(content: 'Enter', widthRatio: 1.5, type: GazeKeyType.enter, keyboardState: state),
    ],
    [
      GazeKey(content: 'a', keyboardState: state),
      GazeKey(content: 's', keyboardState: state),
      GazeKey(content: 'd', keyboardState: state),
      GazeKey(content: 'f', keyboardState: state),
      GazeKey(content: 'g', keyboardState: state),
      GazeKey(content: 'h', keyboardState: state),
      GazeKey(content: 'j', keyboardState: state),
      GazeKey(content: 'k', keyboardState: state),
      GazeKey(content: 'l', keyboardState: state),
      GazeKey(content: 'ö', keyboardState: state),
      GazeKey(content: 'ä', keyboardState: state),
      GazeKey(content: const ['#', "'"], keyboardState: state),
    ],
    [
      GazeKey(content: Icons.keyboard_arrow_up_rounded, type: GazeKeyType.shift, keyboardState: state),
      GazeKey(content: const ['>', '<'], keyboardState: state),
      GazeKey(content: 'y', keyboardState: state),
      GazeKey(content: 'x', keyboardState: state),
      GazeKey(content: 'c', keyboardState: state),
      GazeKey(content: 'v', keyboardState: state),
      GazeKey(content: 'b', keyboardState: state),
      GazeKey(content: 'n', keyboardState: state),
      GazeKey(content: 'm', keyboardState: state),
      GazeKey(content: const [',', ';'], keyboardState: state),
      GazeKey(content: const ['.', ':'], keyboardState: state),
      GazeKey(content: const ['-', '_'], keyboardState: state),
    ],
    [
      if (!GazePlatform.isMobile) GazeKey(content: 'ctrl', widthRatio: 1.5, type: GazeKeyType.ctrl, keyboardState: state),
      if (GazePlatform.isWindows) GazeKey(content: 'win', widthRatio: 1.2, type: GazeKeyType.win, keyboardState: state),
      if (!GazePlatform.isMobile) GazeKey(content: 'alt', widthRatio: 1.5, type: GazeKeyType.alt, keyboardState: state),
      GazeKey(content: ' ', widthRatio: 11.7, keyboardState: state),
      if (!GazePlatform.isMobile) GazeKey(content: 'alt gr', widthRatio: 1.5, type: GazeKeyType.alt, keyboardState: state),
      if (GazePlatform.isWindows) GazeKey(content: 'win', widthRatio: 1.2, type: GazeKeyType.win, keyboardState: state),
      if (!GazePlatform.isMobile) GazeKey(content: 'ctrl', widthRatio: 1.5, type: GazeKeyType.ctrl, keyboardState: state),
      if (state.type == GazeKeyboardType.extended) GazeKey(content: Icons.keyboard_hide, widthRatio: 2, type: GazeKeyType.close, keyboardState: state),
    ],
  ];
}
