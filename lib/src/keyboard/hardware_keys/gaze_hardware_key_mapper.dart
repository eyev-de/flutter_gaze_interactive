//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'gaze_hardware_key_action.dart';
import 'gaze_hardware_key_command.dart';

/// Whether hardware keys are handled on [platform]: always on desktop (macOS, Windows, Linux), on iOS and Android only
/// when [debug] is set (debug builds, so developers can type with the host keyboard in the simulator / emulator). Release
/// builds keep mobile off because assistive switches often pose as hardware keyboards and would type into the field.
bool gazeHardwareKeysSupported(TargetPlatform platform, {bool debug = kDebugMode}) => switch (platform) {
  TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux => true,
  TargetPlatform.android || TargetPlatform.iOS => debug,
  TargetPlatform.fuchsia => false,
};

/// Whether [character] is text a key press may insert: no control characters (C0, DEL, C1) and none of the private-use
/// function key codes macOS reports for arrows, F-keys etc. (U+F700 - U+F8FF).
bool isInsertableKeyCharacter(String? character) {
  if (character == null || character.isEmpty) return false;
  for (final rune in character.runes) {
    if (rune < 0x20 || (rune >= 0x7F && rune <= 0x9F) || (rune >= 0xF700 && rune <= 0xF8FF)) return false;
  }
  return true;
}

/// Maps a hardware key event to an edit of the gaze keyboard text, or null when the key is not ours (the event then goes
/// on to the default text editing shortcuts and the rest of the app). Pure: the modifier state is passed in, and [debug]
/// (see [gazeHardwareKeysSupported]) can be overridden.
///
/// - Shortcuts use Cmd on macOS and iOS and Ctrl elsewhere: C / X / V / A / Z, Shift+Z (redo), Ctrl+Y (redo, not on Apple platforms).
/// - Ctrl+Alt on Windows / Linux is AltGr and types its character (`@`, `{`, ...), it is never a shortcut.
/// - Option on Apple platforms types its character too (`@` is Option+L on a German Mac layout).
/// - Cursor keys with other modifiers than Shift (word / document jumps) are left to the defaults.
GazeHardwareKeyAction? gazeHardwareKeyActionFor(
  KeyEvent event, {
  required TargetPlatform platform,
  bool shift = false,
  bool control = false,
  bool alt = false,
  bool meta = false,
  bool debug = kDebugMode,
}) {
  if (event is KeyUpEvent || !gazeHardwareKeysSupported(platform, debug: debug)) return null;
  final key = event.logicalKey;
  final apple = platform == TargetPlatform.macOS || platform == TargetPlatform.iOS;
  final shortcut = apple ? meta && !control && !alt : control && !alt && !meta;
  if (shortcut) {
    if (key == LogicalKeyboardKey.keyC) return const GazeHardwareKeyAction(GazeHardwareKeyCommand.copy);
    if (key == LogicalKeyboardKey.keyX) return const GazeHardwareKeyAction(GazeHardwareKeyCommand.cut);
    if (key == LogicalKeyboardKey.keyV) return const GazeHardwareKeyAction(GazeHardwareKeyCommand.paste);
    if (key == LogicalKeyboardKey.keyA) return const GazeHardwareKeyAction(GazeHardwareKeyCommand.selectAll);
    if (key == LogicalKeyboardKey.keyZ) return GazeHardwareKeyAction(shift ? GazeHardwareKeyCommand.redo : GazeHardwareKeyCommand.undo);
    if (!apple && !shift && key == LogicalKeyboardKey.keyY) return const GazeHardwareKeyAction(GazeHardwareKeyCommand.redo);
    return null;
  }
  // Any other Cmd / Ctrl combination (Cmd+Left, Ctrl+Left, Ctrl+Backspace, ...) is not ours. Ctrl+Alt stays: AltGr.
  if (meta || (control && (apple || !alt))) return null;

  if (key == LogicalKeyboardKey.backspace) return const GazeHardwareKeyAction(GazeHardwareKeyCommand.backspace);
  if (key == LogicalKeyboardKey.delete) return const GazeHardwareKeyAction(GazeHardwareKeyCommand.deleteForward);
  if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) return const GazeHardwareKeyAction(GazeHardwareKeyCommand.enter);
  if (key == LogicalKeyboardKey.tab) return const GazeHardwareKeyAction(GazeHardwareKeyCommand.tab);
  final cursorCommand = switch (key) {
    LogicalKeyboardKey.arrowLeft => GazeHardwareKeyCommand.moveLeft,
    LogicalKeyboardKey.arrowRight => GazeHardwareKeyCommand.moveRight,
    LogicalKeyboardKey.home => GazeHardwareKeyCommand.moveLineStart,
    LogicalKeyboardKey.end => GazeHardwareKeyCommand.moveLineEnd,
    _ => null,
  };
  if (cursorCommand != null) return alt ? null : GazeHardwareKeyAction(cursorCommand, extendSelection: shift);

  final character = event.character;
  if (isInsertableKeyCharacter(character)) return GazeHardwareKeyAction(GazeHardwareKeyCommand.insertText, text: character);
  return null;
}
