//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import 'gaze_keyboard_state.dart';
import 'keys/gaze_key.dart';
import 'keys/gaze_key_type.enum.dart';
import 'layouts/gaze_keyboard_layouts.dart';
import 'layouts/gaze_keyboard_row_span.dart';

/// The keys grid of the keyboard: the rows of the layout of [state], without the number row / alt / ctrl keys the state turns off.
class GazeKeyboardWidget extends StatelessWidget {
  /// Creates the keys grid for [state].
  const GazeKeyboardWidget({super.key, required this.state});

  /// The keyboard state whose layout is rendered.
  final GazeKeyboardState state;

  @override
  Widget build(BuildContext context) {
    final keys = GazeKeyboardLayouts.get(state.language, state);
    if (!state.withNumbers) keys.removeAt(0);
    if (!state.withAlt) keys[keys.length - 1].removeWhere((key) => key is GazeKey && key.type == GazeKeyType.alt);
    if (!state.withCtrl) keys[keys.length - 1].removeWhere((key) => key is GazeKey && key.type == GazeKeyType.ctrl);
    return Column(
      children: [
        // A row span takes as many row heights as it spans, so every spanned row is as high as a normal row.
        for (final row in keys)
          Flexible(
            flex: GazeKeyboardRowSpan.rowCountOf(row),
            // A row span lays out its own rows and the tall key, so it is not wrapped in a Row.
            child: GazeKeyboardRowSpan.rowCountOf(row) > 1 ? row.first : Row(children: [for (final element in row) element]),
          ),
      ],
    );
  }
}
