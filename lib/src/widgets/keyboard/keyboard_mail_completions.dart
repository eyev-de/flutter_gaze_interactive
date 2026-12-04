//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/dwell_group.dart';
import '../../core/text_editing_controller_notifier.dart';
import '../button/button.dart';
import 'keyboard_state.dart';
import 'keyboards.dart';

enum MailCompletions {
  en,
  de;

  List<String> get completions {
    return this == MailCompletions.de ? ['@gmail.com', '@outlook.de', '@gmx.de', '@web.de'] : ['@gmail.com', '@icloud.com', '@outlook.com', '@gmx.com'];
  }
}

class KeyboardMailCompletions extends StatelessWidget {
  const KeyboardMailCompletions({super.key, required this.state, required this.node});

  final GazeKeyboardState state;
  final FocusNode node;

  @override
  Widget build(BuildContext context) {
    final completions = [if (kDebugMode) '@eyev.de', ...Platform.localeName.endsWith('DE') ? MailCompletions.de.completions : MailCompletions.en.completions];
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Inset by exactly one key of the keys grid below on each side, matching the text field and utility rows.
          const Spacer(),
          Flexible(
            flex: Keyboards.keyColumns(state) - 2,
            child: Row(
              children: completions.map((completion) => _KeyboardMailCompletion(completion: completion, state: state, node: node)).toList(),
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
    final usable = text == '' || (text! as String).contains('@');
    return Flexible(
      child: Padding(
        padding: const EdgeInsets.only(left: 2, right: 2),
        child: GazeButton(
          color: tealColor,
          properties: GazeButtonProperties(
            route: state.route,
            dwellGroup: GazeDwellGroup.keyboard,
            gazeInteractive: !usable,
            innerPadding: const EdgeInsets.all(0),
            borderRadius: BorderRadius.circular(15),
            text: Text(completion, style: Theme.of(context).primaryTextTheme.bodyLarge?.copyWith(color: usable ? textDisabledColor : surfaceColor)),
          ),
          onTap: usable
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
