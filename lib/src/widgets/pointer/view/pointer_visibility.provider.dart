//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pointer_visibility.provider.g.dart';

/// Whether the pointer stays faintly visible while the gaze rests (always in debug builds).
@Riverpod(keepAlive: true)
class GazePointerAlwaysVisible extends _$GazePointerAlwaysVisible {
  @override
  bool build() => kDebugMode;

  /// Switches between visible and hidden while resting; stays visible in debug builds.
  void toggle() {
    state = !state;
    if (kDebugMode) state = true;
  }
}

/// How many past positions the history pointer keeps.
@Riverpod(keepAlive: true)
class GazePointerHistoryNumber extends _$GazePointerHistoryNumber {
  @override
  int build() => 50;

  /// Sets the number of kept positions.
  // ignore: use_setters_to_change_properties
  void set(int limit) => state = limit;
}
