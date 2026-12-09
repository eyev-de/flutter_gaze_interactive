//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../button/gaze_button.dart';

/// The footer of the date picker: the cancel and the select button.
class DatePickerSubmit extends StatelessWidget {
  /// Creates the footer; a `null` label falls back to the [GazeStrings] of the context.
  const DatePickerSubmit({
    super.key,
    required this.route,
    required this.dwellMs,
    required this.onCancel,
    required this.onSelect,
    this.cancelLabel,
    this.selectLabel,
  });

  /// The route the buttons belong to.
  final String route;

  /// Dwell time override in ms for the buttons; `null` = the default dwell time applies.
  final int? dwellMs;

  /// Called when the cancel button is activated.
  final VoidCallback onCancel;

  /// Called when the select button is activated.
  final VoidCallback onSelect;

  /// Text of the cancel button; `null` = the [GazeStrings] of the context.
  final String? cancelLabel;

  /// Text of the select button; `null` = the [GazeStrings] of the context.
  final String? selectLabel;

  @override
  Widget build(BuildContext context) {
    final theme = GazeTheme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Row(
        children: [
          const Spacer(flex: 3),
          Flexible(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: GazeButton(
                properties: GazeButtonProperties(
                  route: route,
                  animationDuration: dwellMs,
                  text: Text(cancelLabel ?? GazeStrings.of(context).cancel, style: TextStyle(color: theme.onSurface)),
                ),
                onTap: onCancel,
              ),
            ),
          ),
          Flexible(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: GazeButton(
                color: theme.accent,
                properties: GazeButtonProperties(
                  route: route,
                  animationDuration: dwellMs,
                  text: Text(selectLabel ?? GazeStrings.of(context).select, style: TextStyle(color: theme.contentOn(theme.accent))),
                ),
                onTap: onSelect,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
