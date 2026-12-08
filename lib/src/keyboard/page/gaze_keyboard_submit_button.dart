//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/gaze_dwell_group.enum.dart';
import '../../theme/gaze_color_contrast.dart';
import '../../theme/gaze_theme.dart';
import '../../widgets/button/gaze_button.dart';
import '../gaze_keyboard_state.dart';
import '../sizes/gaze_keyboard_key_sizing.dart';
import '../sizes/gaze_keyboard_size_settings.provider.dart';
import '../speech/keyboard_speech_session.provider.dart';

/// The submit button (top left, two keys wide): closes the keyboard; shows [GazeKeyboardState.submitLabel] next to the icon when set.
class GazeKeyboardSubmitButton extends ConsumerWidget {
  /// Creates the submit button of [height]; [onBack] is called when it is tapped.
  const GazeKeyboardSubmitButton({super.key, required this.height, required this.state, this.onBack});

  /// Height of the button, one key row.
  final double height;

  /// The keyboard state providing the route, icon and label.
  final GazeKeyboardState state;

  /// Called with the context after the tap, once speech input is stopped; the host pops the dialog there.
  final void Function(BuildContext)? onBack;

  void _onTap(BuildContext context, WidgetRef ref) {
    ref.read(state.disableStateProvider.notifier).set(false);
    ref.read(gazeKeyboardSpeechToTextProvider.notifier).stop();
    onBack?.call(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = state.submitLabel;
    final theme = GazeTheme.of(context);
    final onAccent = theme.accent.onColor(theme: theme);
    // Without a label the button stays exactly what it always was: a bare icon, sized by the button itself.
    if (label == null) {
      return SizedBox(
        height: height,
        child: GazeButton(
          onTap: () => _onTap(context, ref),
          color: theme.accent,
          properties: GazeButtonProperties(
            innerPadding: const EdgeInsets.all(0),
            icon: Icon(state.submitIcon, color: onAccent),
            direction: Axis.horizontal,
            route: state.route,
            dwellGroup: GazeDwellGroup.keyboard,
          ),
        ),
      );
    }
    // With a label the button mirrors the utility row: same configured-size-wins-over-auto rule, same sizing helpers,
    // so icon and text match the buttons right below it instead of introducing a second scale (user decision 2026-09-14).
    final configuredFontSize = ref.watch(gazeKeyboardUtilityFontSizeProvider);
    final configuredIconSize = ref.watch(gazeKeyboardUtilityIconSizeProvider);
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final iconSize = configuredIconSize > 0 ? configuredIconSize : GazeKeyboardKeySizing.optimalUtilityIconSize(constraints);
          final fontSize = configuredFontSize > 0 ? configuredFontSize : GazeKeyboardKeySizing.optimalUtilityFontSize(constraints);
          return GazeButton(
            onTap: () => _onTap(context, ref),
            color: theme.accent,
            properties: GazeButtonProperties(
              innerPadding: const EdgeInsets.all(0),
              icon: Icon(state.submitIcon, color: onAccent, size: iconSize),
              // Scale down only, so a long translation shrinks instead of overflowing the two-key wide button.
              text: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(color: onAccent, fontSize: fontSize),
                ),
              ),
              // Icon over text (the default direction), the way every labelled utility button on this keyboard is built
              // (user decision 2026-09-14 - side by side, the label was cut off next to the icon).
              route: state.route,
              dwellGroup: GazeDwellGroup.keyboard,
            ),
          );
        },
      ),
    );
  }
}
