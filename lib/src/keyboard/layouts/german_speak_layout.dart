//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';

import '../gaze_keyboard_state.dart';
import '../keys/gaze_key.dart';
import '../keys/gaze_key_content.model.dart';
import '../keys/gaze_key_type.enum.dart';

/// The German speak keys of the keyboard of [state]: a list of rows.
List<List<Widget>> germanSpeakLayout(GazeKeyboardState state) {
  return [
    [
      const Spacer(),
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
    ],
    [
      GazeKey(content: GazeKeyVariants.icons(CupertinoIcons.shift, CupertinoIcons.shift_fill), type: GazeKeyType.shift, keyboardState: state),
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
    ],
    [
      const Spacer(),
      GazeKey(content: const GazeKeyText('y'), keyboardState: state),
      GazeKey(content: const GazeKeyText('x'), keyboardState: state),
      GazeKey(content: const GazeKeyText('c'), keyboardState: state),
      GazeKey(content: const GazeKeyText('v'), keyboardState: state),
      GazeKey(content: const GazeKeyText(' '), widthRatio: 2, keyboardState: state),
      GazeKey(content: const GazeKeyText('b'), keyboardState: state),
      GazeKey(content: const GazeKeyText('n'), keyboardState: state),
      GazeKey(content: const GazeKeyText('m'), keyboardState: state),
      GazeKey(content: GazeKeyVariants.stackedChars('.', ','), keyboardState: state),
      GazeKey(content: GazeKeyVariants.stackedChars('?', '!'), keyboardState: state),
    ],
  ];
}
