//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';

import 'gaze_hardware_key_command.dart';

/// A hardware key press mapped to an edit of the gaze keyboard text (see `gazeHardwareKeyActionFor`).
@immutable
class GazeHardwareKeyAction {
  /// Creates an action of [command]; [text] only goes with [GazeHardwareKeyCommand.insertText].
  const GazeHardwareKeyAction(this.command, {this.text, this.extendSelection = false});

  /// What the key press does to the text.
  final GazeHardwareKeyCommand command;

  /// The characters to insert, only for [GazeHardwareKeyCommand.insertText].
  final String? text;

  /// Shift held on a cursor move: move the selection extent instead of the caret.
  final bool extendSelection;

  @override
  bool operator ==(Object other) =>
      other is GazeHardwareKeyAction && other.command == command && other.text == text && other.extendSelection == extendSelection;

  @override
  int get hashCode => Object.hash(command, text, extendSelection);

  @override
  String toString() => 'GazeHardwareKeyAction($command, text: $text, extendSelection: $extendSelection)';
}
