//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import 'gaze_strings_scope.dart';

/// Every user-visible text of the gaze widgets, with English defaults. Provide translations with a `GazeStringsScope`.
@immutable
class GazeStrings {
  /// Creates the strings; every text defaults to English.
  const GazeStrings({
    this.copy = 'Copy',
    this.copyAll = 'Copy All',
    this.cut = 'Cut',
    this.cutAll = 'Cut All',
    this.paste = 'Paste',
    this.select = 'Select',
    this.cursor = 'Cursor',
    this.deleteCharacter = 'Character',
    this.deleteWord = 'Word',
    this.deleteAll = 'All',
    this.undo = 'Undo',
    this.redo = 'Redo',
    this.enterKey = 'Enter',
    this.keyboard = 'Keyboard',
    this.cancel = 'Cancel',
    this.delete = 'Delete',
    this.deleteAllDialogText = 'Do you really want to delete the whole text?',
    this.weekdays = const ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'],
    this.microphoneDisabledTitle = 'Microphone disabled (macOS debug)',
    this.microphoneDisabledText =
        'Speech recognition is turned off here because the app was started via "flutter run" / hot reload.\n\n'
        'On macOS the speech-recognition permission is attributed to the launching process (the terminal or VS Code), which has no usage '
        'description, so requesting it would crash the app.\n\n'
        'To test the microphone, launch the standalone build instead of using flutter run (e.g. open the built .app directly). Note that the '
        'standalone app does not support hot reload.',
    this.ok = 'OK',
  });

  /// The strings of [context]: the nearest `GazeStringsScope`, else the English defaults.
  // ignore: prefer_constructors_over_static_methods
  static GazeStrings of(BuildContext context) => GazeStringsScope.maybeOf(context) ?? const GazeStrings();

  /// Label of the copy button while text is selected.
  final String copy;

  /// Label of the copy button without a selection (copies the whole text).
  final String copyAll;

  /// Label of the cut button while text is selected.
  final String cut;

  /// Label of the cut button without a selection (cuts the whole text).
  final String cutAll;

  /// Label of the paste button.
  final String paste;

  /// Label of the select button and of the delete button while text is selected.
  final String select;

  /// Label of the cursor movement buttons.
  final String cursor;

  /// Label of the button that deletes one character.
  final String deleteCharacter;

  /// Label of the button that deletes one word.
  final String deleteWord;

  /// Label of the button that deletes the whole text.
  final String deleteAll;

  /// Label of the undo button.
  final String undo;

  /// Label of the redo button.
  final String redo;

  /// Label of the enter key.
  final String enterKey;

  /// Semantic label of the keyboard dialog.
  final String keyboard;

  /// Cancel button (delete dialog, date picker).
  final String cancel;

  /// Title of the delete dialog and its confirm button.
  final String delete;

  /// Question of the delete dialog.
  final String deleteAllDialogText;

  /// Short names of the seven weekdays, Monday first, for the header of the date picker.
  final List<String> weekdays;

  /// Title of the dialog explaining the disabled microphone (macOS debug builds only).
  final String microphoneDisabledTitle;

  /// Text of the dialog explaining the disabled microphone (macOS debug builds only).
  final String microphoneDisabledText;

  /// Label of a dialog's dismiss button.
  final String ok;

  /// A copy with the given texts replaced.
  GazeStrings copyWith({
    String? copy,
    String? copyAll,
    String? cut,
    String? cutAll,
    String? paste,
    String? select,
    String? cursor,
    String? deleteCharacter,
    String? deleteWord,
    String? deleteAll,
    String? undo,
    String? redo,
    String? enterKey,
    String? keyboard,
    String? cancel,
    String? delete,
    String? deleteAllDialogText,
    List<String>? weekdays,
    String? microphoneDisabledTitle,
    String? microphoneDisabledText,
    String? ok,
  }) => GazeStrings(
    copy: copy ?? this.copy,
    copyAll: copyAll ?? this.copyAll,
    cut: cut ?? this.cut,
    cutAll: cutAll ?? this.cutAll,
    paste: paste ?? this.paste,
    select: select ?? this.select,
    cursor: cursor ?? this.cursor,
    deleteCharacter: deleteCharacter ?? this.deleteCharacter,
    deleteWord: deleteWord ?? this.deleteWord,
    deleteAll: deleteAll ?? this.deleteAll,
    undo: undo ?? this.undo,
    redo: redo ?? this.redo,
    enterKey: enterKey ?? this.enterKey,
    keyboard: keyboard ?? this.keyboard,
    cancel: cancel ?? this.cancel,
    delete: delete ?? this.delete,
    deleteAllDialogText: deleteAllDialogText ?? this.deleteAllDialogText,
    weekdays: weekdays ?? this.weekdays,
    microphoneDisabledTitle: microphoneDisabledTitle ?? this.microphoneDisabledTitle,
    microphoneDisabledText: microphoneDisabledText ?? this.microphoneDisabledText,
    ok: ok ?? this.ok,
  );
}
