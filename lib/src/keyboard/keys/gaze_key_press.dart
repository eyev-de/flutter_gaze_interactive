//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../gaze_keyboard_state.dart';
import '../layouts/gaze_keyboard_type.enum.dart';
import '../speech/keyboard_speech_session.provider.dart';
import '../text/gaze_text_edits.extension.dart';
import 'gaze_key_content.model.dart';
import 'gaze_key_content_view.dart';
import 'gaze_key_type.enum.dart';

/// What a press of a key with [content] inserts: the text of its label, or null for keys that only change the keyboard state.
///
/// A single letter label is upper case while [shift] is active; [Icons.space_bar] inserts a space.
String? gazeKeyPressedText({required GazeKeyContent content, required GazeKeyType type, required bool shift, required bool signs}) {
  final label = content.labelFor(shift: shift, signs: signs);
  if (content is GazeKeyVariants) {
    switch (type) {
      case GazeKeyType.shift:
      case GazeKeyType.caps:
      case GazeKeyType.signs:
      case GazeKeyType.close:
        return null;
      case GazeKeyType.alt:
      case GazeKeyType.ctrl:
      case GazeKeyType.del:
      case GazeKeyType.enter:
      case GazeKeyType.tab:
      case GazeKeyType.win:
      case GazeKeyType.none:
        return label is GazeKeyText && !label.isBlank ? label.text : null;
    }
  }
  return switch (label) {
    GazeKeyText(:final text) => shift && text.length == 1 && gazeKeyShiftableCharacters.hasMatch(text) ? text.toUpperCase() : text,
    GazeKeyIcon(:final icon) => icon == Icons.space_bar ? ' ' : null,
  };
}

/// Applies a press of a key of [type] with the inserted [data] to the keyboard [keyboardState].
void applyGazeKeyPress(WidgetRef ref, BuildContext context, GazeKeyboardState keyboardState, GazeKeyType type, String? data) {
  final shift = ref.read(keyboardState.shiftStateProvider);
  final alt = ref.read(keyboardState.altStateProvider);
  final signs = ref.read(keyboardState.signsStateProvider);
  final ctrl = ref.read(keyboardState.ctrlStateProvider);
  final capsLock = ref.read(keyboardState.capsLockStateProvider);

  keyboardState.onKey?.call(data: data, type: type);
  switch (type) {
    case GazeKeyType.none:
      if (data != null) keyboardState.controller.insert(data, keyboardState.type, keyboardState.inputFormatters);
      if (shift) ref.read(keyboardState.shiftStateProvider.notifier).set(false);
      if (alt) ref.read(keyboardState.altStateProvider.notifier).set(false);
      if (ctrl) ref.read(keyboardState.ctrlStateProvider.notifier).set(false);
    case GazeKeyType.shift:
      ref.read(keyboardState.shiftStateProvider.notifier).set(!shift);
    case GazeKeyType.caps:
      ref.read(keyboardState.capsLockStateProvider.notifier).set(!capsLock);
    case GazeKeyType.del:
      keyboardState.controller.backspace(keyboardState.inputFormatters);
    case GazeKeyType.enter:
      if (keyboardState.type == GazeKeyboardType.editor) keyboardState.controller.insert('\n', keyboardState.type, keyboardState.inputFormatters);
    case GazeKeyType.tab:
      if (keyboardState.type == GazeKeyboardType.editor) keyboardState.controller.insert('\t', keyboardState.type, keyboardState.inputFormatters);
    case GazeKeyType.ctrl:
      ref.read(keyboardState.ctrlStateProvider.notifier).set(!ctrl);
    case GazeKeyType.alt:
      ref.read(keyboardState.altStateProvider.notifier).set(!alt);
    case GazeKeyType.close:
      ref.read(keyboardState.disableStateProvider.notifier).set(false);
      ref.read(gazeKeyboardSpeechToTextProvider.notifier).stop();
      keyboardState.onTabClose?.call(context);
    case GazeKeyType.win:
      break;
    case GazeKeyType.signs:
      // shift / capsLock becomes unselected when signs is pressed
      if (shift) ref.read(keyboardState.shiftStateProvider.notifier).set(false);
      if (capsLock) ref.read(keyboardState.capsLockStateProvider.notifier).set(false);
      ref.read(keyboardState.signsStateProvider.notifier).set(!signs);
  }
}
