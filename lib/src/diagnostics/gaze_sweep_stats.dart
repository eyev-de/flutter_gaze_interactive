//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

/// Counters of one hit-test sweep (reset at the start of every sweep; plain ints, no allocation).
class GazeSweepStats {
  /// Registered elements the sweep looked at.
  int registered = 0;

  /// Elements skipped because they do not belong to the current route.
  int filtered = 0;

  /// Elements whose bounds are not known.
  int nullBounds = 0;

  /// Errors thrown by elements or their callbacks.
  int errors = 0;

  /// Elements that were measured (route accepted, bounds known) without throwing.
  int reachable = 0;

  /// Starts a new sweep over [registered] elements.
  void reset(int registered) {
    this.registered = registered;
    filtered = 0;
    nullBounds = 0;
    errors = 0;
    reachable = 0;
  }
}
