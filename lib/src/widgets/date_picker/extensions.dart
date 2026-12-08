//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math';

/// Calendar comparisons of a [DateTime] that ignore the time of day.
extension DateOnlyCompare on DateTime {
  /// Whether this and [other] are on the same day of the same month and year.
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// Whether this and [other] are in the same month of the same year.
  bool isSameMonth(DateTime other) {
    return year == other.year && month == other.month;
  }

  /// This date without the time of day.
  DateTime get dateOnly => DateTime(year, month, day);

  /// Whether this date lies in a month before the month of [other], whatever the day.
  bool isBeforeMonth(DateTime other) => year * 12 + month < other.year * 12 + other.month;

  /// Whether this date lies in a month after the month of [other], whatever the day.
  bool isAfterMonth(DateTime other) => year * 12 + month > other.year * 12 + other.month;

  /// This date moved by [months] months; the day is kept, or the last day of the target month if it has fewer days.
  DateTime addMonths(int months) {
    final target = DateTime(year, month + months);
    return DateTime(target.year, target.month, min(day, DateTime(target.year, target.month + 1, 0).day));
  }

  /// This date (without the time of day) limited to the days from [first] to [last], both on date level.
  DateTime clampedTo(DateTime first, DateTime last) {
    final date = dateOnly;
    if (date.isBefore(first.dateOnly)) return first.dateOnly;
    if (date.isAfter(last.dateOnly)) return last.dateOnly;
    return date;
  }
}
