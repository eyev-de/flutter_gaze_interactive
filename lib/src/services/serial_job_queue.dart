//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;

/// Runs async jobs strictly one after the other and never lets a failing job break the chain.
class SerialJobQueue {
  Future<void> _tail = Future<void>.value();

  /// Completes when everything queued so far has finished.
  Future<void> get idle => _tail;

  /// Queues [job]; it starts after all earlier jobs finished. The result completes when [job] did, errors are swallowed (logged in debug).
  Future<void> run(Future<void> Function() job) {
    final done = _tail.then((_) async {
      try {
        await job();
      } catch (e) {
        debugPrint('GazeSoundPlayer: $e');
      }
    });
    _tail = done;
    return done;
  }
}

/// Index of the pool player after [current] (round robin).
int nextPoolIndex(int current, int size) => (current + 1) % size;
