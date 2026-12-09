//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/scheduler.dart';

import '../core/gaze_clock.dart';

/// Decides when the cached element bounds must be re-measured because something animates.
///
/// `GazeBoundsReporter` only reports when an element paints, but an animated ancestor transform (route transition, scale / slide / scroll animation)
/// moves an element behind a `RepaintBoundary` without repainting it. So the bounds are re-measured while any animation runs (throttled, driven by
/// the gaze samples) and once in the frame in which the last animation settled (driven by the frame loop, so it works without gaze samples).
class GazeBoundsRefresher {
  /// Creates a refresher that calls [_refresh] when bounds must be re-measured and [_isActive] says the owner is still alive.
  GazeBoundsRefresher(this._clock, this._refresh, this._isActive);

  /// Minimum gap between two refreshes while something animates.
  static const _whileAnimatingMs = 50;

  final GazeClock _clock;
  final void Function() _refresh;
  final bool Function() _isActive;
  int _lastRefreshMs = -1000000;
  bool _animationsRunning = false;
  bool _watching = false;

  /// Call per gaze sample: re-measures at most every 50 ms while an animation runs, costs nothing while the UI is still.
  void refreshWhileAnimating() {
    if (SchedulerBinding.instance.transientCallbackCount == 0) return;
    final now = _clock.now();
    if (now - _lastRefreshMs < _whileAnimatingMs) return;
    _lastRefreshMs = now;
    _refresh();
  }

  /// Registers (once) the frame callback that re-measures in the frame in which the last running animation ended. Holds this object weakly,
  /// because persistent frame callbacks can not be removed.
  void watchAnimationSettle() {
    if (_watching) return;
    _watching = true;
    final weak = WeakReference<GazeBoundsRefresher>(this);
    SchedulerBinding.instance.addPersistentFrameCallback((_) => weak.target?._onFrame());
  }

  void _onFrame() {
    if (!_isActive()) return;
    if (SchedulerBinding.instance.transientCallbackCount > 0) {
      _animationsRunning = true;
    } else if (_animationsRunning) {
      _animationsRunning = false;
      _refresh();
    }
  }
}
