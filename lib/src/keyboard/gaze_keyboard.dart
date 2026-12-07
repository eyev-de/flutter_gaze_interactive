//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../l10n/gaze_strings.dart';
import 'gaze_keyboard_state.dart';
import 'page/gaze_keyboard_page.dart';

/// Shows the full-screen gaze keyboard as a dialog. Only one keyboard can be open at a time.
abstract final class GazeKeyboard {
  static bool _isShown = false;

  /// Whether a keyboard dialog is open right now.
  static bool get isShown => _isShown;

  /// Opens the keyboard for [state] and completes when it is closed. [before] runs right before it opens, [onBack] is called by its submit and close
  /// keys (the host pops the dialog there), [onDismissed] after it closed. Throws when a keyboard is already open.
  static Future<void> show(
    BuildContext context,
    GazeKeyboardState state,
    void Function()? before,
    void Function(BuildContext)? onBack,
    void Function(BuildContext)? onDismissed,
  ) {
    if (_isShown) throw Exception('Keyboard can only be shown once. Close the open one before calling this again.');
    _isShown = true;
    before?.call();
    state
      ..withProvider = false
      ..onTabClose = onBack;

    return showGeneralDialog(
      context: context,
      barrierColor: Colors.transparent,
      // Deliberately NOT barrierDismissible (the default): the keyboard fills the whole screen, so the barrier is only
      // reachable by accident - the four rounded corners of the background (a BoxDecoration with a borderRadius does not
      // hit-test its corners), the slide-in animation window, and a hardware keyboard's Escape key. Every one of those
      // closed the keyboard mid-typing without the user asking for it.
      barrierLabel: GazeStrings.of(context).keyboard,
      transitionBuilder: (context, animation, secondaryAnimation, child) => SlideTransition(
        position: animation.drive(Tween(begin: const Offset(0, 1), end: Offset.zero)),
        child: child,
      ),
      pageBuilder: (context, animation, secondaryAnimation) => GazeKeyboardPage(state: state, onBack: onBack),
    ).then((value) {
      _isShown = false;
      onDismissed?.call(context);
    });
  }
}
