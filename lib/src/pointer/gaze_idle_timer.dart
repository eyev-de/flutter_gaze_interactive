//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import '../core/constants.dart';

/// Detects that the gaze stream went silent: every [touch] restarts two timers.
///
/// After [gazeInteractiveCursorIdleTimeoutMs] without a sample [onIdle] fires (the elements are left). The held snap target survives short gaps
/// (blinks) and is only dropped by [onGazeLost] once the gaze stayed away for [gazeLossMs].
class GazeIdleTimer {
  /// Creates a timer; [gazeLossMs] is read at every [touch].
  GazeIdleTimer({required this.onIdle, required this.onGazeLost, required this.gazeLossMs});

  /// Called when no sample arrived for the idle timeout.
  final void Function() onIdle;

  /// Called when no sample arrived for [gazeLossMs].
  final void Function() onGazeLost;

  /// The gaze loss tolerance in ms.
  final int Function() gazeLossMs;

  Timer? _idleTimer;
  Timer? _gazeLossTimer;

  /// A gaze sample arrived: restarts both timers.
  void touch() {
    _idleTimer?.cancel();
    _idleTimer = Timer(const Duration(milliseconds: gazeInteractiveCursorIdleTimeoutMs), onIdle);
    _gazeLossTimer?.cancel();
    _gazeLossTimer = Timer(Duration(milliseconds: gazeLossMs()), onGazeLost);
  }
}
