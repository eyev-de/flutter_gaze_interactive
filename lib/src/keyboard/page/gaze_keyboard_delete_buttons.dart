//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gaze_strings.dart';
import '../gaze_keyboard_state.dart';
import '../utility_buttons/gaze_keyboard_delete_button.dart';

/// Delete char and delete word to the right of the text field; collapses into one two-key wide delete button while text is selected.
class GazeKeyboardDeleteButtons extends ConsumerWidget {
  /// Creates the delete buttons; each is [keyWidth] times two wide and [height] high.
  const GazeKeyboardDeleteButtons({super.key, required this.state, required this.node, required this.keyWidth, required this.height});

  /// The keyboard state the buttons edit.
  final GazeKeyboardState state;

  /// Focus node of the text field, given back the focus after an edit.
  final FocusNode node;

  /// Width of one key of the keys grid.
  final double keyWidth;

  /// Height of one key row.
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selecting = ref.watch(state.selectingStateProvider);
    if (selecting) {
      return SizedBox(
        width: 2 * keyWidth,
        height: height + 2, // Compensating the top and bottom padding
        child: GazeKeyboardDeleteButton(state: state, node: node, label: GazeStrings.of(context).select),
      );
    }
    return SizedBox(
      width: 2 * keyWidth,
      height: height + 2, // Compensating the top and bottom padding
      child: GazeKeyboardDeleteButton(state: state, node: node),
    );
  }
}
