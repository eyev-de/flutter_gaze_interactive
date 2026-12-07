//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/simple_notifiers.dart';
import 'gaze_keyboard_state.dart';
import 'keys/gaze_key.dart';
import 'keys/gaze_key_type.enum.dart';
import 'layouts/keyboards.dart';

/// The keys grid of the keyboard: the rows of the layout of [state], without the number row / alt / ctrl keys the state turns off.
class GazeKeyboardWidget extends ConsumerWidget {
  /// Creates the keys grid for [state].
  GazeKeyboardWidget({Key? key, required this.state}) : super(key: key);

  /// The keyboard state whose layout is rendered.
  final GazeKeyboardState state;

  /// Provider that makes the keys grid rebuild with [state] while [GazeKeyboardState.withProvider] is set.
  late final stateProvider = NotifierProvider<SimpleNotifier<GazeKeyboardState>, GazeKeyboardState>(() => SimpleNotifier(state));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return state.withProvider ? _keyboard(ref.watch(stateProvider)) : _keyboard(state);
  }

  Widget _keyboard(GazeKeyboardState state) {
    final lang = state.language;
    final keys = Keyboards.get(lang, state);
    if (!state.withNumbers) keys.removeAt(0);
    if (!state.withAlt) keys[keys.length - 1].removeWhere((key) => key is GazeKey && key.type == GazeKeyType.alt);
    if (!state.withCtrl) keys[keys.length - 1].removeWhere((key) => key is GazeKey && key.type == GazeKeyType.ctrl);
    return Column(
      children: [
        for (final row in keys) Flexible(child: Row(children: [for (final element in row) element])),
      ],
    );
  }
}
