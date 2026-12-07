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
  const GazeKeyboardUtilityButton({super.key, required this.state, required this.node, this.label, this.textStyle});

  final GazeKeyboardState state;
  final FocusNode node;

  /// The label under the icon; `null` = the text of the button from the [GazeStrings] of the context.
  final String? label;
  final TextStyle? textStyle;
}
