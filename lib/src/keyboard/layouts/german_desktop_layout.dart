//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../core/gaze_platform.dart';
import '../gaze_keyboard_state.dart';
import '../keys/gaze_key.dart';
import '../keys/gaze_key_content.model.dart';
import '../keys/gaze_key_type.enum.dart';
import 'gaze_keyboard_type.enum.dart';

/// The German desktop keys of the keyboard of [state]: a list of rows.
List<List<Widget>> germanDesktopLayout(GazeKeyboardState state) {
  return [
    [
      GazeKey(content: GazeKeyVariants.chars('^', '°'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('1', '!'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('2', '"'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('3', '@'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('4', r'$'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('5', '%'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('6', '&'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('7', '/'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('8', '('), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('9', ')'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('0', '='), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('ß', '?'), keyboardState: state),
    ],
    [
      GazeKey(content: const GazeKeyIcon(Icons.keyboard_tab_rounded), type: GazeKeyType.tab, keyboardState: state),
      GazeKey(content: const GazeKeyText('q'), keyboardState: state),
      GazeKey(content: const GazeKeyText('w'), keyboardState: state),
      GazeKey(content: const GazeKeyText('e'), keyboardState: state),
      GazeKey(content: const GazeKeyText('r'), keyboardState: state),
      GazeKey(content: const GazeKeyText('t'), keyboardState: state),
      GazeKey(content: const GazeKeyText('z'), keyboardState: state),
      GazeKey(content: const GazeKeyText('u'), keyboardState: state),
      GazeKey(content: const GazeKeyText('i'), keyboardState: state),
      GazeKey(content: const GazeKeyText('o'), keyboardState: state),
      GazeKey(content: const GazeKeyText('p'), keyboardState: state),
      GazeKey(content: const GazeKeyText('ü'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('+', '*'), keyboardState: state),
      GazeKey(content: const GazeKeyText('Enter'), widthRatio: 1.5, type: GazeKeyType.enter, keyboardState: state),
    ],
    [
      GazeKey(content: const GazeKeyText('a'), keyboardState: state),
      GazeKey(content: const GazeKeyText('s'), keyboardState: state),
      GazeKey(content: const GazeKeyText('d'), keyboardState: state),
      GazeKey(content: const GazeKeyText('f'), keyboardState: state),
      GazeKey(content: const GazeKeyText('g'), keyboardState: state),
      GazeKey(content: const GazeKeyText('h'), keyboardState: state),
      GazeKey(content: const GazeKeyText('j'), keyboardState: state),
      GazeKey(content: const GazeKeyText('k'), keyboardState: state),
      GazeKey(content: const GazeKeyText('l'), keyboardState: state),
      GazeKey(content: const GazeKeyText('ö'), keyboardState: state),
      GazeKey(content: const GazeKeyText('ä'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('#', "'"), keyboardState: state),
    ],
    [
      GazeKey(content: const GazeKeyIcon(Icons.keyboard_arrow_up_rounded), type: GazeKeyType.shift, keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('>', '<'), keyboardState: state),
      GazeKey(content: const GazeKeyText('y'), keyboardState: state),
      GazeKey(content: const GazeKeyText('x'), keyboardState: state),
      GazeKey(content: const GazeKeyText('c'), keyboardState: state),
      GazeKey(content: const GazeKeyText('v'), keyboardState: state),
      GazeKey(content: const GazeKeyText('b'), keyboardState: state),
      GazeKey(content: const GazeKeyText('n'), keyboardState: state),
      GazeKey(content: const GazeKeyText('m'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars(',', ';'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('.', ':'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.chars('-', '_'), keyboardState: state),
    ],
    [
      if (!GazePlatform.isMobile) GazeKey(content: const GazeKeyText('ctrl'), widthRatio: 1.5, type: GazeKeyType.ctrl, keyboardState: state),
      if (GazePlatform.isWindows) GazeKey(content: const GazeKeyText('win'), widthRatio: 1.2, type: GazeKeyType.win, keyboardState: state),
      if (!GazePlatform.isMobile) GazeKey(content: const GazeKeyText('alt'), widthRatio: 1.5, type: GazeKeyType.alt, keyboardState: state),
      GazeKey(content: const GazeKeyText(' '), widthRatio: 11.7, keyboardState: state),
      if (!GazePlatform.isMobile) GazeKey(content: const GazeKeyText('alt gr'), widthRatio: 1.5, type: GazeKeyType.alt, keyboardState: state),
      if (GazePlatform.isWindows) GazeKey(content: const GazeKeyText('win'), widthRatio: 1.2, type: GazeKeyType.win, keyboardState: state),
      if (!GazePlatform.isMobile) GazeKey(content: const GazeKeyText('ctrl'), widthRatio: 1.5, type: GazeKeyType.ctrl, keyboardState: state),
      if (state.type == GazeKeyboardType.extended)
        GazeKey(content: const GazeKeyIcon(Icons.keyboard_hide), widthRatio: 2, type: GazeKeyType.close, keyboardState: state),
    ],
  ];
}
