//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dwell_group.dart';
import '../../core/extensions.dart';
import '../../theme/gaze_theme.dart';
import '../../widgets/button/button.dart';
import '../gaze_keyboard_state.dart';
import '../sizes/gaze_keyboard_computed_sizes.provider.dart';
import '../sizes/gaze_keyboard_key_sizing.dart';
import '../sizes/gaze_keyboard_size_settings.provider.dart';

/// The common look of the utility buttons: icon over a label, sized by the utility size settings (or auto), one keyboard dwell group.
class GazeKeyboardUtilityBaseButton extends ConsumerWidget {
  /// Creates a utility button of [icon] in the gaze [route].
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

  /// The gaze route the button is active on.
  final String route;

  /// The icon above the [text].
  final IconData icon;

  /// The keyboard state; the button is disabled while its [GazeKeyboardState.disableStateProvider] is set. `null` = never disabled.
  final GazeKeyboardState? state;

  /// Color of the icon; `null` = the contrast color of the button.
  final Color? iconColor;

  /// The label under the icon; `null` = icon only.
  final String? text;

  /// Style of the label; its color and size are adjusted to the button.
  final TextStyle? textStyle;

  /// Called when the dwell completes.
  final Function()? onTap;

  /// Color of the button; `null` = the faded accent of the [GazeTheme].
  final Color? backgroundColor;

  /// Padding between the border and the content.
  final EdgeInsets innerPadding;

  /// Corner radius of the button.
  final BorderRadius borderRadius;

  /// Whether the button fires again while the gaze stays on it.
  final bool reselectable;

  /// Whether icon and label sit next to each other instead of on top of each other.
  final bool horizontal;

  /// Whether the button reacts to gaze dwell.
  final bool gazeInteractive;

  /// Dwell time override of this button in ms; `null` = the keyboard dwell time ([GazeDwellGroup.keyboard]) applies.
  final int? dwellMs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disabled = state != null && ref.watch(state!.disableStateProvider);
    final gazeTheme = GazeTheme.of(context);
    final buttonColor = disabled ? gazeTheme.disabledButton : backgroundColor ?? gazeTheme.accent.disabled;
    final signColor = buttonColor.onColor(theme: gazeTheme, disabled: disabled);

    // The utility buttons have their own font / icon size settings, independent
    // from the regular keys: a configured size (> 0) wins, otherwise the size
    // auto-adapts to the button's box (0 == auto, see GazeKeyboardKeySizing).
    final configuredFontSize = ref.watch(gazeKeyboardUtilityFontSizeProvider);
    final configuredIconSize = ref.watch(gazeKeyboardUtilityIconSizeProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final iconSize = configuredIconSize > 0 ? configuredIconSize : GazeKeyboardKeySizing.optimalUtilityIconSize(constraints);
          final fontSize = configuredFontSize > 0 ? configuredFontSize : GazeKeyboardKeySizing.optimalUtilityFontSize(constraints);
          // Publish the resolved sizes so widgets outside the keyboard (e.g. the talk speak / clear buttons) can match it.
          ref.read(gazeKeyboardComputedUtilityFontSizeProvider.notifier).publish(fontSize);
          ref.read(gazeKeyboardComputedUtilityIconSizeProvider.notifier).publish(iconSize);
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
