//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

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
}
