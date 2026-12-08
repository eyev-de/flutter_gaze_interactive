//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';

/// An eye tracker input of the example: feeds gaze samples into `GazeInteractiveState.onGaze` and tells whether a tracker is connected.
abstract interface class GazeSource {
  /// Whether a tracker is connected and delivering gaze.
  ValueListenable<bool> get connected;

  /// Starts connecting in the background; failures are retried quietly.
  void start();

  /// Stops the source and releases the tracker connection.
  Future<void> dispose();
}
