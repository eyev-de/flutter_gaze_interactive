//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:collection';

/// Size-limited insertion for a [Queue] that is used newest first.
extension LimitedQueue<T> on Queue<T> {
  /// Adds [t] at the front and drops the last element once the queue holds more than [limit] elements.
  void addWithLimit(T t, int limit) {
    addFirst(t);
    if (length > limit) {
      removeLast();
    }
  }
}
