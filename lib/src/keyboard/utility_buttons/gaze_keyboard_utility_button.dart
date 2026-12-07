//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gaze_strings.dart';
import '../gaze_keyboard_state.dart';

/// Base of the keyboard utility buttons (copy, cut, delete, move cursors, paste, select, ...).
abstract class GazeKeyboardUtilityButton extends ConsumerWidget {
  /// Creates a utility button of the keyboard [state].
  const GazeKeyboardUtilityButton({super.key, required this.state, required this.node, this.label, this.textStyle});

  /// The keyboard the button edits.
  final GazeKeyboardState state;

  /// The focus node of the text field, requested when the button is pressed.
  final FocusNode node;

  /// The label under the icon; `null` = the text of the button from the [GazeStrings] of the context.
  final String? label;

  /// Style of the label under the icon.
  final TextStyle? textStyle;
}
