//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dwell_group.dart';
import '../../core/extensions.dart';
import '../../gaze_interactive_provider.dart';
import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../button/button.dart';
import 'keyboard_key.dart';
import 'keyboard_state.dart';
import 'keyboards.dart';
import 'utility_buttons/copy.button.dart';
import 'utility_buttons/cut.button.dart';
import 'utility_buttons/delete_all.button.dart';
import 'utility_buttons/delete_word.button.dart';
import 'utility_buttons/move_cursor_down.button.dart';
import 'utility_buttons/move_cursor_left.button.dart';
import 'utility_buttons/move_cursor_right.button.dart';
import 'utility_buttons/move_cursor_up.button.dart';
import 'utility_buttons/paste.button.dart';
import 'utility_buttons/redo.button.dart';
import 'utility_buttons/select.button.dart';
import 'utility_buttons/undo.button.dart';

class GazeKeyboardUtilityButtons extends ConsumerWidget {
  GazeKeyboardUtilityButtons({super.key, required this.state, required this.node, required this.keyWidth, this.type = KeyboardType.extended});

  final GazeKeyboardState state;
  final FocusNode node;
  final KeyboardType? type;

  /// Width of one key of the keys grid below - every utility button is exactly one key wide.
  final double keyWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selecting = ref.watch(state.selectingStateProvider);
    final strings = GazeStrings.of(context);
    // Undo/redo below the two-key submit button, a flexible gap, the select/cursor/copy/paste/cut group below the
    // text field, an empty key below the delete char button and delete all below the delete word button. Every button
    // is exactly one keyboard key wide and the row spans the full screen width, aligning with the keys grid below.
    return Row(
      children: [
        if (state.undoHistoryController != null) ...[
          SizedBox(
            width: keyWidth,
            child: UndoButton(state: state, node: node),
          ),
          SizedBox(
            width: keyWidth,
            child: RedoButton(state: state, node: node),
          ),
        ],
        const Spacer(),
        SizedBox(
          width: keyWidth,
          child: SelectButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: MoveCursorLeftButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: MoveCursorRightButton(state: state, node: node),
        ),
        if (state.onMoveCursorUp != null && state.type == KeyboardType.editor)
          SizedBox(
            width: keyWidth,
            child: MoveCursorUpButton(state: state, node: node),
          ),
        if (state.onMoveCursorDown != null && state.type == KeyboardType.editor)
          SizedBox(
            width: keyWidth,
            child: MoveCursorDownButton(state: state, node: node),
          ),
        SizedBox(
          width: keyWidth,
          child: CopyButton(state: state, node: node, label: selecting ? strings.copy : strings.copyAll),
        ),
        SizedBox(
          width: keyWidth,
          child: PasteButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: CutButton(state: state, node: node, label: selecting ? strings.cut : strings.cutAll),
        ),
        SizedBox(
          width: keyWidth,
          child: DeleteWordButton(state: state, node: node),
        ),
        SizedBox(
          width: keyWidth,
          child: DeleteAllButton(controller: state.controller, node: node, route: state.route, state: state),
        ),
      ],
    );
  }
}

// Gaze Keyboard Utility Buttons should be snapped to
// This includes (copy, cut, delete_all, delete_word, delete, move cursors, paste, select)
abstract class GazeKeyboardUtilityButton extends ConsumerWidget {
  const GazeKeyboardUtilityButton({super.key, required this.state, required this.node, this.label, this.textStyle});

  final GazeKeyboardState state;
  final FocusNode node;

  /// The label under the icon; `null` = the text of the button from the [GazeStrings] of the context.
  final String? label;
  final TextStyle? textStyle;
}

class GazeKeyboardUtilityBaseButton extends ConsumerWidget {
  const GazeKeyboardUtilityBaseButton({
    super.key,
    required this.route,
    required this.icon,
    this.state,
    this.iconColor,
    this.text,
    this.textStyle,
    this.onTap,
    this.backgroundColor,
    this.innerPadding = EdgeInsets.zero,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.reselectable = false,
    this.horizontal = false,
    this.gazeInteractive = true,
    this.dwellMs,
  });

  final String route;
  final IconData icon;
  final GazeKeyboardState? state;

  final Color? iconColor;
  final String? text;
  final TextStyle? textStyle;
  final Function()? onTap;
  final Color? backgroundColor;
  final EdgeInsets innerPadding;
  final BorderRadius borderRadius;
  final bool reselectable;
  final bool horizontal;
  final bool gazeInteractive;

  /// Dwell time override of this button in ms; `null` = the keyboard dwell time ([GazeDwellGroup.keyboard]) applies.
  final int? dwellMs;

  // Last sizes published to the computed utility-size providers. Used to dedupe: every utility button resolves the same
  // size for a given box, so only the first whose value changed schedules the (deferred) publish; the rest skip.
  static double? _lastPublishedUtilityFontSize;
  static double? _lastPublishedUtilityIconSize;

  // Publishes the resolved utility-button sizes to the computed-size providers so other widgets can match them.
  // Deferred to a post-frame callback because the resolve happens inside the LayoutBuilder (mid-build), where
  // mutating providers is not allowed.
  void _publishComputedUtilitySizes(WidgetRef ref, {required double fontSize, required double iconSize}) {
    final publishFont = _lastPublishedUtilityFontSize != fontSize;
    final publishIcon = _lastPublishedUtilityIconSize != iconSize;
    if (!publishFont && !publishIcon) return;
    if (publishFont) _lastPublishedUtilityFontSize = fontSize;
    if (publishIcon) _lastPublishedUtilityIconSize = iconSize;
    final gaze = ref.read(gazeInteractiveProvider);
    final fontNotifier = publishFont ? ref.read(gaze.keyboardComputedUtilityFontSize.notifier) : null;
    final iconNotifier = publishIcon ? ref.read(gaze.keyboardComputedUtilityIconSize.notifier) : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (fontNotifier != null) fontNotifier.set(fontSize);
      if (iconNotifier != null) iconNotifier.set(iconSize);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disabled = state != null && ref.watch(state!.disableStateProvider);
    final gazeTheme = GazeTheme.of(context);
    final buttonColor = disabled ? gazeTheme.disabledButton : backgroundColor ?? gazeTheme.accent.disabled;
    final signColor = buttonColor.onColor(theme: gazeTheme, disabled: disabled);

    // The utility buttons have their own font / icon size settings, independent
    // from the regular keys: a configured size (> 0) wins, otherwise the size
    // auto-adapts to the button's box (0 == auto, see GazeKeyboardKeySizing).
    final configuredFontSize = ref.watch(ref.read(gazeInteractiveProvider).keyboardUtilityFontSize);
    final configuredIconSize = ref.watch(ref.read(gazeInteractiveProvider).keyboardUtilityIconSize);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final iconSize = configuredIconSize > 0 ? configuredIconSize : GazeKeyboardKeySizing.optimalUtilityIconSize(constraints);
          final fontSize = configuredFontSize > 0 ? configuredFontSize : GazeKeyboardKeySizing.optimalUtilityFontSize(constraints);
          // Publish the resolved sizes so widgets outside the keyboard (e.g. the talk speak / clear buttons) can match it.
          _publishComputedUtilitySizes(ref, fontSize: fontSize, iconSize: iconSize);
          // Callers that pass no textStyle keep the default text color.
          final labelStyle = textStyle == null ? TextStyle(fontSize: fontSize) : textStyle!.copyWith(color: signColor, fontSize: fontSize);
          return GazeButton(
            onTap: () => onTap?.call(), // should not be null -> avoid disabled state
            color: buttonColor,
            properties: GazeButtonProperties(
              route: route,
              animationDuration: dwellMs,
              dwellGroup: GazeDwellGroup.keyboard,
              withSound: true,
              reselectable: reselectable,
              borderRadius: borderRadius,
              innerPadding: innerPadding,
              gazeInteractive: gazeInteractive,
              direction: horizontal ? Axis.horizontal : Axis.vertical,
              icon: Icon(icon, color: iconColor ?? signColor, size: iconSize),
              text: text != null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      // Scale down only, so the resolved font size is honoured but
                      // never overflows a narrow button.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(text!, style: labelStyle),
                      ),
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
