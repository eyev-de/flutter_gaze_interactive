//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gaze_strings.dart';
import '../gaze_keyboard_state.dart';

/// A rule evaluated while the button builds, so it may watch providers of the keyboard [state].
typedef GazeKeyboardUtilityRule = bool Function(WidgetRef ref, GazeKeyboardState state);

/// What a utility button does when it is pressed; the focus is already requested.
typedef GazeKeyboardUtilityAction = FutureOr<void> Function(BuildContext context, WidgetRef ref, GazeKeyboardState state);

/// The configuration of a utility button: what it shows, when it is enabled, what it does and how it is colored.
class GazeKeyboardUtilitySpec {
  /// Creates the configuration of a button with [icon] and the label [label] picks from the strings.
  const GazeKeyboardUtilitySpec({
    required this.icon,
    required this.label,
    required this.isEnabled,
    required this.onTap,
    this.isActive,
    this.onDisabledTap,
    this.destructive = false,
    this.reselectable = false,
    this.ignoresDisabledKeyboard = false,
  });

  /// The icon above the label.
  final IconData icon;

  /// Picks the default label from the strings; an empty label shows the icon alone.
  final String Function(GazeStrings strings) label;

  /// Whether the button can be pressed; the disabled look and a null tap apply otherwise.
  final GazeKeyboardUtilityRule isEnabled;

  /// Runs after the focus is requested, while the button is enabled.
  final GazeKeyboardUtilityAction onTap;

  /// Whether the button shows the accent color of a switched-on toggle; `null` = never.
  final GazeKeyboardUtilityRule? isActive;

  /// Runs on a press while the button is disabled, without requesting the focus; `null` = a disabled button does nothing.
  final GazeKeyboardUtilityAction? onDisabledTap;

  /// Whether the button uses the destructive color of the theme.
  final bool destructive;

  /// Whether the button fires again while the gaze stays on it.
  final bool reselectable;

  /// Whether the button stays enabled while the keyboard is disabled (for example during dictation).
  final bool ignoresDisabledKeyboard;
}
