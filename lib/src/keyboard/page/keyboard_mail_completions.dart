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
import '../layouts/gaze_keyboard_layouts.dart';
import '../text/text_editing_controller_notifier.dart';

/// The row of mail completions (such as `@gmail.com`) of an email keyboard; a tap appends the completion to the text.
class KeyboardMailCompletions extends StatelessWidget {
  /// Creates the completions row for [state]; [node] gets the focus back after a tap.
  const KeyboardMailCompletions({super.key, required this.state, required this.node});

  /// The keyboard state providing the text controller and the completions.
  final GazeKeyboardState state;

  /// Focus node of the text field.
  final FocusNode node;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Inset by exactly one key of the keys grid below on each side, matching the text field and utility rows.
          const Spacer(),
          Flexible(
            flex: GazeKeyboardLayouts.keyColumns(state) - 2,
            child: Row(
              children: state.mailCompletions.map((completion) => _KeyboardMailCompletion(completion: completion, state: state, node: node)).toList(),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _KeyboardMailCompletion extends ConsumerWidget {
  _KeyboardMailCompletion({required this.completion, required this.state, required this.node});

  final String completion;
  final GazeKeyboardState state;
  final FocusNode node;

  late final controllerTextProvider = NotifierProvider<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: state.controller),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.watch(controllerTextProvider);
    final blocked = text == '' || text.contains('@');
    final theme = GazeTheme.of(context);
    return Flexible(
      child: Padding(
        padding: const EdgeInsets.only(left: 2, right: 2),
        child: GazeButton(
          color: blocked ? theme.disabledButton : theme.accent,
          disabledColor: theme.disabledButton,
          properties: GazeButtonProperties(
            route: state.route,
            dwellGroup: GazeDwellGroup.keyboard,
            gazeInteractive: !blocked,
            innerPadding: const EdgeInsets.all(0),
            borderRadius: BorderRadius.circular(15),
            text: Text(
              completion,
              style: Theme.of(context).primaryTextTheme.bodyLarge?.copyWith(color: blocked ? theme.disabledContent : theme.accent.onColor(theme: theme)),
            ),
          ),
          onTap: blocked
              ? null
              : () {
                  node.requestFocus();
                  state.controller.text = state.controller.text + completion;
                },
        ),
      ),
    );
  }
}
