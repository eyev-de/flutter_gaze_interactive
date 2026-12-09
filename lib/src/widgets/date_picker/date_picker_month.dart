//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../button/gaze_button.dart';
import 'extensions.dart';

/// One month of the date picker: the weekday header and the grid of day buttons.
class DatePickerMonth extends StatelessWidget {
  /// Creates the grid of [month]; days outside [firstDate] / [lastDate] are not actionable.
  const DatePickerMonth({
    super.key,
    required this.month,
    required this.currentDay,
    required this.firstDate,
    required this.lastDate,
    required this.route,
    required this.dwellMs,
    required this.onDay,
  });

  /// Any date within the month to show.
  final DateTime month;

  /// The day of the month that is currently picked.
  final int currentDay;

  /// The earliest date that can be picked.
  final DateTime firstDate;

  /// The latest date that can be picked.
  final DateTime lastDate;

  /// The route the buttons belong to.
  final String route;

  /// Dwell time override in ms for the buttons; `null` = the default dwell time applies.
  final int? dwellMs;

  /// Called with the day of the month when a day button is activated.
  final ValueChanged<int> onDay;

  @override
  Widget build(BuildContext context) {
    final firstWeekday = DateTime(month.year, month.month).weekday;
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    final weeks = ((lastDay + firstWeekday) / 7).ceil();
    final style = Theme.of(context).primaryTextTheme.headlineSmall?.copyWith(color: GazeTheme.of(context).onSurface);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(
        children: [
          Row(
            children: [
              for (final weekday in GazeStrings.of(context).weekdays)
                Expanded(
                  child: Text(weekday, style: style, textAlign: TextAlign.center),
                ),
            ],
          ),
          const Padding(padding: EdgeInsets.fromLTRB(20, 10, 20, 10), child: Divider()),
          for (var w = 0; w < weeks; w++)
            Flexible(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (var d = 1; d <= 7; d++)
                    DatePickerDay(
                      month: month,
                      week: w,
                      weekday: d,
                      firstWeekday: firstWeekday,
                      lastDay: lastDay,
                      currentDay: currentDay,
                      firstDate: firstDate,
                      lastDate: lastDate,
                      route: route,
                      dwellMs: dwellMs,
                      onDay: onDay,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A cell of the month grid: a day button, or a spacer for the cells before the first / after the last day.
class DatePickerDay extends StatelessWidget {
  /// Creates the cell of the [weekday] (1 = Monday) in the [week]th row (0-based) of [month].
  const DatePickerDay({
    super.key,
    required this.month,
    required this.week,
    required this.weekday,
    required this.firstWeekday,
    required this.lastDay,
    required this.currentDay,
    required this.firstDate,
    required this.lastDate,
    required this.route,
    required this.dwellMs,
    required this.onDay,
  });

  /// Any date within the month the cell belongs to.
  final DateTime month;

  /// The 0-based row of the cell.
  final int week;

  /// The column of the cell, 1 = Monday.
  final int weekday;

  /// The weekday of the first day of the month.
  final int firstWeekday;

  /// The last day of the month.
  final int lastDay;

  /// The day of the month that is currently picked.
  final int currentDay;

  /// The earliest date that can be picked.
  final DateTime firstDate;

  /// The latest date that can be picked.
  final DateTime lastDate;

  /// The route the button belongs to.
  final String route;

  /// Dwell time override in ms for the button; `null` = the default dwell time applies.
  final int? dwellMs;

  /// Called with the day of the month when the button is activated.
  final ValueChanged<int> onDay;

  @override
  Widget build(BuildContext context) {
    // Everything is counting with a starting 0 so add 1 in the end.
    // Calculate the actual day
    final day = (weekday + (week * 7)) - firstWeekday + 1;

    if ((week == 0 && weekday < firstWeekday) || day > lastDay) {
      return const Spacer();
    }

    final theme = GazeTheme.of(context);
    final onPanel = theme.onSurface;
    final accent = theme.accent;
    final thisDay = DateTime(month.year, month.month, day);
    final isToday = DateTime.now().isSameDay(thisDay);

    final tooLate = thisDay.isAfter(lastDate);
    final tooEarly = thisDay.isBefore(firstDate);

    final tooEaryOrTooLate = tooEarly || tooLate;
    final actionable = currentDay != day && !tooLate && !tooEarly;
    final selected = currentDay == day;
    // The selected day is not actionable, so the button paints its accent dimmed: pick the content for what is seen over the panel.
    final dayContent = selected ? theme.contentOn(Color.alphaBlend(accent.withValues(alpha: 0.3), theme.panel)) : onPanel;

    return Flexible(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: GazeButton(
          color: selected ? accent : Colors.transparent,
          properties: GazeButtonProperties(
            route: route,
            animationDuration: dwellMs,
            text: Text('$day', style: TextStyle(color: tooEaryOrTooLate ? onPanel.withValues(alpha: 0.54) : dayContent)),
            borderColor: isToday ? accent : Colors.transparent,
            gazeInteractive: actionable,
          ),
          onTap: actionable ? () => onDay(day) : null,
        ),
      ),
    );
  }
}
