//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import 'gaze_keyboard_utility_base_button.dart';
import 'gaze_keyboard_utility_button.dart';
import 'gaze_keyboard_utility_spec.dart';

/// A utility button rendered from a [GazeKeyboardUtilitySpec]: the one implementation behind copy, cut, delete, cursor, paste, select, undo and redo.
abstract class GazeKeyboardUtilitySpecButton extends GazeKeyboardUtilityButton {
  /// Creates a button of the keyboard [state] that renders [spec].
  const GazeKeyboardUtilitySpecButton({super.key, required super.state, required super.node, super.label, super.textStyle});

  /// What the button shows and does.
  GazeKeyboardUtilitySpec get spec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spec = this.spec;
    final theme = GazeTheme.of(context);
    final text = label ?? spec.label(GazeStrings.of(context));
    final enabled = spec.isEnabled(ref, state) && (spec.ignoresDisabledKeyboard || !ref.watch(state.disableStateProvider));
    final active = spec.isActive?.call(ref, state) ?? false;
    final onDisabledTap = spec.onDisabledTap;
    return GazeKeyboardUtilityBaseButton(
      route: state.route,
      icon: spec.icon,
      text: text.isEmpty ? null : text,
      textStyle: textStyle,
      horizontal: text.isEmpty,
      reselectable: spec.reselectable,
      disabled: !enabled,
      backgroundColor: spec.destructive
          ? theme.destructive
          : active
          ? theme.accent
          : null,
      onTap: enabled
          ? () async {
              node.requestFocus();
              await spec.onTap(context, ref, state);
            }
          : onDisabledTap == null
          ? null
          : () => onDisabledTap(context, ref, state),
    );
  }
}
