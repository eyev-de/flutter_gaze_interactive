//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:skyle_api/api.dart' as skyle;

import 'gaze_source.dart';

/// Optional gaze input from a Skyle eye tracker over gRPC; one example of feeding a real tracker into `GazeInteractiveState.onGaze`.
///
/// [start] connects to the tracker in the background. Without a tracker nothing happens (the connection keeps retrying quietly) and
/// mouse / touch input of the example keeps working. While connected, the gaze stream feeds [onGaze]; the stream is restarted when
/// it fails or goes quiet for [streamTimeout].
class SkyleGazeSource implements GazeSource {
  SkyleGazeSource({required this.onGaze, skyle.ET? et}) : _et = et ?? skyle.ET();

  /// Receives every gaze sample as a screen position.
  final void Function(Offset position) onGaze;

  /// gRPC port of the Skyle service (the Skyle X app uses the same).
  static const int grpcPort = 50052;

  /// A gaze stream without a sample for this long counts as dead and is restarted.
  static const Duration streamTimeout = Duration(seconds: 5);

  /// Pause before reconnecting or restarting the gaze stream.
  static const Duration retryDelay = Duration(seconds: 3);

  final skyle.ET _et;
  final ValueNotifier<bool> _connected = ValueNotifier(false);
  StreamSubscription<skyle.Connection>? _connectionSubscription;
  StreamSubscription<skyle.DataState<skyle.Point>>? _gazeSubscription;
  Timer? _retryTimer;
  bool _disposed = false;

  /// Whether a tracker is connected.
  @override
  ValueListenable<bool> get connected => _connected;

  /// Starts connecting. Safe to call once; failures are retried silently.
  @override
  void start() {
    if (_disposed || _connectionSubscription != null) return;
    _connectionSubscription = _et.connectionStream.listen(_onConnection);
    unawaited(_connect());
  }

  Future<void> _connect() async {
    if (_disposed) return;
    try {
      // Blocks until the tracker is connected or gave up; the reconnection cycle itself keeps running inside ET.
      await _et.connect(grpcPort: grpcPort);
    } on skyle.StillRunningException {
      // Already running: the connection stream reports the state.
    } on Object catch (error) {
      debugPrint('Skyle connect failed (no tracker?): $error');
      _retryTimer?.cancel();
      _retryTimer = Timer(retryDelay, () => unawaited(_connect()));
    }
  }

  void _onConnection(skyle.Connection connection) {
    if (_disposed) return;
    final isConnected = connection == skyle.Connection.connected;
    _connected.value = isConnected;
    if (isConnected) {
      _startGaze();
    } else {
      unawaited(_stopGaze());
    }
  }

  void _startGaze() {
    if (_disposed || _et.connection != skyle.Connection.connected) return;
    unawaited(_gazeSubscription?.cancel());
    _gazeSubscription = _et.gaze
        .start()
        .timeout(streamTimeout, onTimeout: (sink) => sink.addError('Gaze stream timeout'))
        .listen(
          _onGazeData,
          onError: (Object error) {
            debugPrint('Skyle gaze stream error, restarting: $error');
            _restartGaze();
          },
        );
  }

  void _onGazeData(skyle.DataState<skyle.Point> data) {
    if (data is skyle.DataSuccess<skyle.Point> && data.data != null) {
      onGaze(Offset(data.data!.x, data.data!.y));
    } else if (data is skyle.DataFailed<skyle.Point>) {
      debugPrint('Skyle gaze failed, restarting: ${data.error}');
      _restartGaze();
    }
  }

  void _restartGaze() {
    _retryTimer?.cancel();
    _retryTimer = Timer(retryDelay, () async {
      await _stopGaze();
      _startGaze();
    });
  }

  Future<void> _stopGaze() async {
    final subscription = _gazeSubscription;
    _gazeSubscription = null;
    await subscription?.cancel();
    try {
      await _et.gaze.stop();
    } on Object catch (_) {
      // Not streaming (any more): nothing to stop.
    }
  }

  /// Stops the gaze stream and the connection.
  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _retryTimer?.cancel();
    await _connectionSubscription?.cancel();
    await _stopGaze();
    try {
      await _et.disconnect();
    } on Object catch (_) {
      // Never connected: nothing to disconnect.
    }
    _connected.dispose();
  }
}
