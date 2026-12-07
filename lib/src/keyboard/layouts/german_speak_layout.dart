//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';

import '../gaze_keyboard_state.dart';
import '../keys/gaze_key.dart';
import '../keys/gaze_key_type.enum.dart';

/// The German speak keys of the keyboard of [state]: a list of rows.
List<List<Widget>> germanSpeakLayout(GazeKeyboardState state) {
  return [
    [
      const Spacer(),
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
    ],
    [
      GazeKey(content: const [CupertinoIcons.shift, CupertinoIcons.shift_fill], type: GazeKeyType.shift, keyboardState: state),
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
    ],
    [
      const Spacer(),
      GazeKey(content: 'y', keyboardState: state),
      GazeKey(content: 'x', keyboardState: state),
      GazeKey(content: 'c', keyboardState: state),
      GazeKey(content: 'v', keyboardState: state),
      GazeKey(content: ' ', widthRatio: 2, keyboardState: state),
      GazeKey(content: 'b', keyboardState: state),
      GazeKey(content: 'n', keyboardState: state),
      GazeKey(content: 'm', keyboardState: state),
      GazeKey(content: const ['.', ','], keyboardState: state, stacked: true),
      GazeKey(content: const ['?', '!'], keyboardState: state, stacked: true),
    ],
  ];
}
