//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

/// Monotonic milliseconds shared by all gaze components (dwell clock, rate limits). [now] is replaceable in tests.
class GazeClock {
  final Stopwatch _stopwatch = Stopwatch()..start();

  /// Returns the current time in ms; assign another function to control time in tests.
  late int Function() now = () => _stopwatch.elapsedMilliseconds;
}
