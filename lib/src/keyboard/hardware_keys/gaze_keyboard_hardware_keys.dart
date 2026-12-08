//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../gaze_keyboard_state.dart';
import 'gaze_hardware_key_applier.dart';
import 'gaze_hardware_key_mapper.dart';

/// Routes hardware key presses to the gaze keyboard text on desktop (macOS, Windows, Linux) and on iOS / Android in debug
/// builds only (simulator / emulator), while the focus is inside [child] - the read-only text field of the gaze keyboard,
/// which never receives platform text input on purpose (it would clobber [GazeKeyboardState.controller]). Key presses
/// bubble from the field's focus node up to this widget before the app-wide default text editing shortcuts see them. A
/// no-op wrapper on mobile release builds.
class GazeKeyboardHardwareKeys extends ConsumerWidget {
  /// Creates the hardware key handler of [state] around [child].
  const GazeKeyboardHardwareKeys({super.key, required this.state, required this.child});

  /// The keyboard state whose text the hardware keys edit.
  final GazeKeyboardState state;

  /// The widget (the text field of the keyboard) whose focus receives the key presses.
  final Widget child;

  KeyEventResult _onKeyEvent(WidgetRef ref, KeyEvent event) {
    // A disabled keyboard (e.g. while speech to text runs) takes no gaze keys, so no hardware keys either.
    if (ref.read(state.disableStateProvider)) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    final action = gazeHardwareKeyActionFor(
      event,
      platform: defaultTargetPlatform,
      shift: keyboard.isShiftPressed,
      control: keyboard.isControlPressed,
      alt: keyboard.isAltPressed,
      meta: keyboard.isMetaPressed,
    );
    if (action == null || !applyGazeHardwareKeyAction(state, action)) return KeyEventResult.ignored;
    // Keep the select mode of the gaze utility buttons in sync, like the gaze cursor buttons do.
    if (ref.read(state.selectingStateProvider)) {
      ref.read(state.selectingWordStateProvider.notifier).set(state.controller.selection.textInside(state.controller.text).isNotEmpty);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!gazeHardwareKeysSupported(defaultTargetPlatform)) return child;
    return Focus(canRequestFocus: false, skipTraversal: true, includeSemantics: false, onKeyEvent: (node, event) => _onKeyEvent(ref, event), child: child);
  }
}
