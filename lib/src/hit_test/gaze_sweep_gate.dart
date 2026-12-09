//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui';

/// Limits how often the hit-test sweep runs: a sample that moved less than 4 px since the last sweep is skipped, unless the last sweep is older
/// than 200 ms (elements can appear, disappear or toggle interactivity under a perfectly still gaze, so the sweep repeats periodically).
class GazeSweepGate {
  static const double _thresholdSq = 16;
  static const int _maxAgeMs = 200;

  final Stopwatch _age = Stopwatch()..start();
  Offset? _last;

  /// Whether the sweep must run for [position]; remembers it as the last sweep position when it does.
  bool shouldSweep(Offset position) {
    final last = _last;
    if (last != null && (position - last).distanceSquared < _thresholdSq && _age.elapsedMilliseconds < _maxAgeMs) return false;
    _last = position;
    _age.reset();
    return true;
  }

  /// Makes the next sample sweep, whatever its position.
  void reset() => _last = null;
}
