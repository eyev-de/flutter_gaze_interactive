//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../gaze_keyboard_state.dart';
import '../text/clipboard.provider.dart';

/// The enabled rules the utility buttons share.
abstract final class GazeKeyboardUtilityRules {
  /// There is text in the text field.
  static bool hasText(WidgetRef ref, GazeKeyboardState state) => ref.watch(state.controllerTextProvider).isNotEmpty;

  /// There is text, and while the select mode is on, a word is selected.
  static bool hasTextToEdit(WidgetRef ref, GazeKeyboardState state) {
    final selecting = ref.watch(state.selectingStateProvider);
    final wordSelected = ref.watch(state.selectingWordStateProvider);
    return !(selecting && !wordSelected) && hasText(ref, state);
  }

  /// The clipboard holds text.
  static bool hasClipboardText(WidgetRef ref, GazeKeyboardState state) => ref.watch(clipboardTextProvider).isNotEmpty;

  /// The select mode is off and there is an edit to undo.
  static bool canUndo(WidgetRef ref, GazeKeyboardState state) => !ref.watch(state.selectingStateProvider) && ref.watch(state.canUndoProvider);

  /// The select mode is off and there is an edit to redo.
  static bool canRedo(WidgetRef ref, GazeKeyboardState state) => !ref.watch(state.selectingStateProvider) && ref.watch(state.canRedoProvider);
}
