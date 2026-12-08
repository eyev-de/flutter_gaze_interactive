//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../theme/gaze_theme.dart';
import '../button/gaze_button.dart';
import 'extensions.dart';

/// The header of the date picker: the picked date, the year button and the buttons to page to the previous / next month.
class DatePickerControl extends StatelessWidget {
  /// Creates the header for the [current] date; months outside [firstDate] / [lastDate] are blocked.
  const DatePickerControl({
    super.key,
    required this.current,
    required this.firstDate,
    required this.lastDate,
    required this.route,
    required this.dwellMs,
    required this.onYears,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  /// The currently picked date.
  final DateTime current;

  /// The earliest month that can be paged to.
  final DateTime firstDate;

  /// The latest month that can be paged to.
  final DateTime lastDate;

  /// The route the buttons belong to.
  final String route;

  /// Dwell time override in ms for the buttons; `null` = the default dwell time applies.
  final int? dwellMs;

  /// Called when the year button is activated.
  final VoidCallback onYears;

  /// Called when the previous month button is activated.
  final VoidCallback onPreviousMonth;

  /// Called when the next month button is activated.
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final theme = GazeTheme.of(context);
    final onPanel = theme.onSurface;
    final blockNext = !current.isBeforeMonth(lastDate);
    final blockPrevious = !current.isAfterMonth(firstDate);
    final style = Theme.of(context).primaryTextTheme.displayLarge?.copyWith(color: onPanel);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Row(
        children: [
          Flexible(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(25, 0, 5, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(flex: 2, child: Text(DateFormat('EEE, MMM d').format(current), style: style)),
                  Flexible(
                    child: GazeButton(
                      properties: GazeButtonProperties(route: route, animationDuration: dwellMs),
                      onTap: onYears,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: theme.accent, width: 3),
                        ),
                        child: Text('${current.year}', textAlign: TextAlign.center, style: style),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(5, 0, 0, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: GazeButton(
                      properties: GazeButtonProperties(
                        route: route,
                        animationDuration: dwellMs,
                        icon: Icon(Icons.arrow_back, color: blockPrevious ? onPanel.withValues(alpha: 0.54) : onPanel),
                        direction: Axis.horizontal,
                        gazeInteractive: !blockPrevious,
                      ),
                      onTap: blockPrevious ? null : onPreviousMonth,
                    ),
                  ),
                  Flexible(flex: 3, child: Text(DateFormat('MMMM').format(current), style: style)),
                  Flexible(
                    child: GazeButton(
                      properties: GazeButtonProperties(
                        route: route,
                        animationDuration: dwellMs,
                        icon: Icon(Icons.arrow_forward, color: blockNext ? onPanel.withValues(alpha: 0.54) : onPanel),
                        direction: Axis.horizontal,
                        gazeInteractive: !blockNext,
                      ),
                      onTap: blockNext ? null : onNextMonth,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
