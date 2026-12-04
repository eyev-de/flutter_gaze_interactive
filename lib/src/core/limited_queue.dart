//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:collection';

extension LimitedQueue<T> on Queue<T> {
  void addWithLimit(T t, int limit) {
    addFirst(t);
    if (length > limit) {
      removeLast();
    }
  }
}
