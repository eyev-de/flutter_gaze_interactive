//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pulsator/pulsator.dart';

import '../../core/extensions.dart';
import '../../core/gaze_dwell_group.enum.dart';
import '../../core/gaze_platform.dart';
import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_color_contrast.dart';
import '../../theme/gaze_theme.dart';
import '../../widgets/button/gaze_button.dart';
import '../speech/keyboard_speech_locale.provider.dart';
import '../speech/keyboard_speech_session.provider.dart';
import '../speech/keyboard_text_field_status.dart';
import '../text/text_editing_controller_notifier.dart';
import 'gaze_keyboard_utility_button.dart';

/// Safe permission probe for macOS debug. `SpeechToText.hasPermission` maps to a pure status read (`SFSpeechRecognizer.authorizationStatus()` +
/// `AVCaptureDevice.authorizationStatus`) and never calls `requestAuthorization`, so it cannot crash. If it returns true the responsible process
/// (terminal/IDE) is already authorized, so `initialize()` reads `.authorized` and skips the crashing prompt - the real mic can then be used even
/// under `flutter run`. If false (the usual case, since VS Code/terminal has no speech usage description) we fall back to the info button.
final _macOSDebugSpeechAvailableProvider = FutureProvider.autoDispose<bool>((ref) async => ref.read(gazeKeyboardSpeechToTextProvider).hasPermission());

/// Starts and stops dictation into the text of the keyboard; shows a muted microphone when speech recognition is unavailable.
class GazeKeyboardMicrophoneButton extends GazeKeyboardUtilityButton {
  /// Creates a microphone button of the keyboard [state].
  GazeKeyboardMicrophoneButton({
    super.key,
    required super.state,
    required super.node,
    super.label,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.disabledColor,
    this.highlightColor,
    this.iconColor,
    this.height,
  });

  /// Corner radius of the button.
  final BorderRadius borderRadius;

  /// Color of the icon while the microphone is unavailable; `null` = [GazeTheme.disabledContent].
  final Color? disabledColor;

  /// Color of the pulse while listening; `null` = [GazeTheme.accent].
  final Color? highlightColor;

  /// Color of the icon while listening; `null` = the contrast color of the pulse.
  final Color? iconColor;

  /// Height of the button; `null` = as high as available.
  final double? height;

  /// Rebuilds the button when the text of the controller changes.
  late final controllerProvider = NotifierProvider<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: state.controller),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // On macOS in debug mode, requesting the speech-recognition permission crashes the app: when launched via `flutter run` / hot reload, macOS
    // attributes the request to the launching process (terminal/IDE), which has no usage description, and kills the app. So we first probe the
    // already-granted status (safe, no prompt). Only if it is already authorized do we render the real mic; otherwise show an info button and never
    // touch the speech-to-text init provider. This keeps the "VS Code already has permission" path working while preventing the crash otherwise.
    if (kDebugMode && GazePlatform.isMacOS) {
      final alreadyAuthorized = ref.watch(_macOSDebugSpeechAvailableProvider).maybeWhen(data: (granted) => granted, orElse: () => false);
      if (!alreadyAuthorized) {
        return _MicrophoneDebugInfoButton(route: state.route, height: height, borderRadius: borderRadius);
      }
    }
    ref.watch(gazeKeyboardSpeechToTextStatusProvider);
    final selecting = ref.watch(state.selectingStateProvider);
    final isListening = ref.watch(gazeKeyboardSpeechToTextIsListeningProvider);
    final disabled = selecting || (!isListening && ref.watch(state.disableStateProvider));
    final textIsEmpty = ref.watch(controllerProvider) == '';

    // if delete button is used -> stop speech to text
    ref.listen(controllerProvider, (before, after) async {
      if (after == '') {
        ref.read(gazeKeyboardSpeechToTextStatusProvider.notifier).status = KeyboardTextFieldStatus(cursor: -1);
        ref.read(state.disableStateProvider.notifier).set(false);
        await ref.read(gazeKeyboardSpeechToTextProvider.notifier).stop();
        if (!context.mounted) return;
      }
    });
    final available = ref.watch(gazeKeyboardSpeechToTextAvailableProvider);
    return available.when(
      data: (data) {
        if (data == null || data == false) {
          return _MicrophoneButton(route: state.route, icon: Icons.mic_off, disabledColor: disabledColor, disabled: true, height: height);
        }
        return _MicrophoneButton(
          route: state.route,
          isListening: isListening,
          disabled: disabled,
          borderRadius: borderRadius,
          disabledColor: disabledColor,
          highlightColor: highlightColor,
          iconColor: iconColor,
          height: height,
          onTap: () async {
            node.requestFocus();
            if (isListening == false) {
              final selection = state.controller.value.selection;
              final status = textIsEmpty
                  ? KeyboardTextFieldStatus(cursor: 0)
                  : KeyboardTextFieldStatus(
                      before: selection.textBefore(state.controller.text),
                      after: selection.textAfter(state.controller.text),
                      cursor: state.controller.selection.baseOffset,
                    );
              ref.read(gazeKeyboardSpeechToTextStatusProvider.notifier).status = status;
              ref.read(gazeKeyboardSpeechToTextIsListeningProvider.notifier).listen();
              ref.read(state.disableStateProvider.notifier).set(true);
              await ref.read(gazeKeyboardSpeechToTextProvider.notifier).listen(controller: state.controller);
              if (!context.mounted) return;
            } else {
              ref.read(state.disableStateProvider.notifier).set(false);
              await ref.read(gazeKeyboardSpeechToTextProvider.notifier).stop();
              if (!context.mounted) return;
            }
          },
        );
      },
      loading: () => _MicrophoneButton(route: state.route, isLoading: true, height: height),
      error: (err, _) {
        debugPrint(err.toString());
        return _MicrophoneButton(route: state.route, icon: Icons.mic_off, disabled: true, disabledColor: disabledColor, height: height);
      },
    );
  }
}

class _MicrophoneButton extends StatelessWidget {
  const _MicrophoneButton({
    required this.route,
    this.onTap,
    this.height,
    this.iconColor,
    this.highlightColor,
    this.icon = Icons.mic,
    this.disabled = false,
    this.isLoading = false,
    this.isListening = false,
    this.disabledColor,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
  });

  final String route;
  final void Function()? onTap;
  final double? height;
  final Color? iconColor;
  final Color? highlightColor;
  final IconData icon;
  final bool disabled;
  final bool isLoading;
  final bool isListening;
  final Color? disabledColor;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final gazeTheme = GazeTheme.of(context);
    final color = highlightColor ?? gazeTheme.accent;
    const _loading = Center(child: SizedBox.square(dimension: 30, child: CircularProgressIndicator(strokeWidth: 2)));
    final _icon = isListening
        ? PulseIcon(
            icon: icon,
            pulseColor: color,
            iconColor: iconColor ?? color.onColor(theme: gazeTheme),
            iconSize: 30,
            innerSize: 40,
            pulseSize: 80,
          )
        : SizedBox(
            width: 80,
            child: Icon(icon, size: 30, color: disabled ? disabledColor ?? gazeTheme.disabledContent : gazeTheme.accent.disabled.onColor(theme: gazeTheme)),
          );
    return SizedBox(
      width: 80,
      child: GazeButton(
        properties: GazeButtonProperties(route: route, direction: Axis.horizontal, borderRadius: borderRadius, dwellGroup: GazeDwellGroup.keyboard),
        onTap: disabled ? null : onTap,
        child: Align(
          alignment: Alignment.bottomRight,
          child: SizedBox(height: height ?? double.infinity, child: isLoading ? _loading : _icon),
        ),
      ),
    );
  }
}

/// Shown in place of the real microphone on macOS in debug mode when speech recognition is not already authorized. Tapping it explains why dictation
/// is unavailable under `flutter run` / hot reload and how to test it (launch the standalone build). It reads no speech-to-text provider, so the
/// speech engine never initializes and the app cannot be killed by the missing-usage-description TCC check.
class _MicrophoneDebugInfoButton extends StatelessWidget {
  const _MicrophoneDebugInfoButton({required this.route, this.height, this.borderRadius = const BorderRadius.all(Radius.circular(20))});

  final String route;
  final double? height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final strings = GazeStrings.of(context);
    return _MicrophoneButton(
      route: route,
      icon: Icons.mic_off,
      height: height,
      borderRadius: borderRadius,
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(strings.microphoneDisabledTitle),
          content: Text(strings.microphoneDisabledText),
          actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.ok))],
        ),
      ),
    );
  }
}
