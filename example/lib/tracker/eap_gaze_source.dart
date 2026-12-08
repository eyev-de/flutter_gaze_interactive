//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_skyle/flutter_skyle.dart' as skyle;

import 'gaze_source.dart';

/// Gaze input from a Skyle eye tracker over EAP / USB (Android, package `flutter_skyle`); feeds `GazeInteractiveState.onGaze`.
///
/// The plugin owns the USB link and reconnects by itself. This class only reacts to the link: on every ready edge (link synced) it enables
/// the gaze stream and sends the display info; [connected] is true while the link is ready.
///
/// Units: the tracker maps its gaze onto the display it was told about with `sendDisplayInfo`, and delivers the gaze in the pixels of that
/// display info's resolution. Like Skyle X, the display info carries the LOGICAL resolution (physical pixels / devicePixelRatio) plus the
/// physical size in mm, so the gaze arrives in logical pixels, the space `onGaze` expects. No further conversion is needed.
class EapGazeSource with WidgetsBindingObserver implements GazeSource {
  EapGazeSource({required this.onGaze, skyle.SkyleClient? client, Future<skyle.DisplayInfo?> Function()? resolveDisplayInfo})
    : _client = client ?? skyle.SkyleClient(),
      _resolveDisplayInfo = resolveDisplayInfo ?? resolveAndroidDisplayInfo;

  /// Receives every gaze sample as a screen position in logical pixels.
  final void Function(Offset position) onGaze;

  /// Pause before retrying a failed connect or a failed enable / display info send.
  static const Duration retryDelay = Duration(seconds: 2);

  /// How often a link edge retries its enable / display info sends before giving up until the next edge.
  static const int sendAttempts = 6;

  static const MethodChannel _displayChannel = MethodChannel('de.eyev.gazeinteractive.example/display');
  static const double _mmPerInch = 25.4;

  final skyle.SkyleClient _client;
  final Future<skyle.DisplayInfo?> Function() _resolveDisplayInfo;
  final ValueNotifier<bool> _connected = ValueNotifier(false);
  StreamSubscription<skyle.ConnectionState>? _stateSubscription;
  StreamSubscription<skyle.GazesData>? _gazeSubscription;
  Timer? _retryTimer;
  skyle.DisplayInfo? _sentDisplayInfo;
  int _linkEpoch = 0;
  bool _started = false;
  bool _disposed = false;

  /// Whether the link to the tracker is ready.
  @override
  ValueListenable<bool> get connected => _connected;

  /// The current display as the tracker needs it: the logical resolution and the physical size in mm of the whole display.
  ///
  /// Resolution = physical pixels / density (Flutter's devicePixelRatio), mm = physical pixels / dpi, as in Skyle X. Null while the metrics
  /// are not available or incomplete.
  static Future<skyle.DisplayInfo?> resolveAndroidDisplayInfo() async {
    try {
      final metrics = await _displayChannel.invokeMapMethod<String, Object?>('getDisplayMetrics');
      if (metrics == null) return null;
      return displayInfoFromMetrics(
        widthPixels: (metrics['widthPixels'] as num).toInt(),
        heightPixels: (metrics['heightPixels'] as num).toInt(),
        density: (metrics['density'] as num).toDouble(),
        xdpi: (metrics['xdpi'] as num).toDouble(),
        ydpi: (metrics['ydpi'] as num).toDouble(),
      );
    } on Object catch (error) {
      debugPrint('Display metrics unavailable: $error');
      return null;
    }
  }

  /// Display info for physical [widthPixels] x [heightPixels] at [density] and [xdpi] / [ydpi]; null for unusable values.
  @visibleForTesting
  static skyle.DisplayInfo? displayInfoFromMetrics({
    required int widthPixels,
    required int heightPixels,
    required double density,
    required double xdpi,
    required double ydpi,
  }) {
    if (widthPixels <= 0 || heightPixels <= 0 || density <= 0 || xdpi <= 0 || ydpi <= 0) return null;
    return skyle.DisplayInfo(
      resolution: skyle.Sizeu((widthPixels / density).round(), (heightPixels / density).round()),
      sizeMm: skyle.Size2d(widthPixels / xdpi * _mmPerInch, heightPixels / ydpi * _mmPerInch),
    );
  }

  /// Starts the client and connects in the background. Safe to call once; without a tracker nothing happens.
  @override
  void start() {
    if (_disposed || _started) return;
    _started = true;
    try {
      _client.initialize();
    } on Object catch (error) {
      debugPrint('Skyle EAP unavailable: $error');
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    _gazeSubscription = _client.gazeDataStream.listen((data) => onGaze(Offset(data.combined.smoothed.x, data.combined.smoothed.y)));
    _stateSubscription = _client.stateStream.listen(_onState);
    // The engine may start against a link that is already up: treat it as an edge.
    _onState(_client.currentState);
    unawaited(_connect());
  }

  Future<void> _connect() async {
    if (_disposed) return;
    try {
      await _client.connect();
    } on Object catch (error) {
      debugPrint('Skyle EAP connect failed (no tracker?): $error');
      _retryTimer?.cancel();
      _retryTimer = Timer(retryDelay, () => unawaited(_connect()));
    }
  }

  void _onState(skyle.ConnectionState state) {
    if (_disposed) return;
    final ready = state.isReady;
    if (ready == _connected.value) return;
    _linkEpoch++;
    _connected.value = ready;
    // Device power cycles drop the enables and the display, so every ready edge sends them again.
    if (ready) {
      _sentDisplayInfo = null;
      unawaited(_onLinkReady(_linkEpoch));
    }
  }

  /// Enables the gaze stream and sends the display info. Both are single messages without an ack, so they are retried until both went out;
  /// a newer link edge supersedes this run.
  Future<void> _onLinkReady(int epoch) async {
    var gazeOn = false;
    var displayInfoSent = false;
    for (var attempt = 1; attempt <= sendAttempts; attempt++) {
      if (_isStale(epoch)) return;
      gazeOn = gazeOn || await _try('enableGaze', () => _client.enableGaze(true));
      displayInfoSent = displayInfoSent || await _sendDisplayInfo(epoch);
      if (gazeOn && displayInfoSent) return;
      await Future<void>.delayed(retryDelay);
    }
    debugPrint('Skyle EAP setup incomplete after $sendAttempts attempts (gaze=$gazeOn displayInfo=$displayInfoSent)');
  }

  bool _isStale(int epoch) => _disposed || epoch != _linkEpoch || !_connected.value;

  Future<bool> _sendDisplayInfo(int epoch) async {
    final info = await _resolveDisplayInfo();
    if (info == null || _isStale(epoch)) return false;
    if (_sentDisplayInfo != null && !_displayInfoChanged(_sentDisplayInfo!, info)) return true;
    final sent = await _try('sendDisplayInfo', () => _client.sendDisplayInfo(info));
    if (sent) _sentDisplayInfo = info;
    return sent;
  }

  Future<bool> _try(String label, Future<void> Function() send) async {
    try {
      await send();
      return true;
    } on Object catch (error) {
      debugPrint('Skyle EAP $label failed: $error');
      return false;
    }
  }

  static bool _displayInfoChanged(skyle.DisplayInfo a, skyle.DisplayInfo b) {
    return a.resolution.width != b.resolution.width ||
        a.resolution.height != b.resolution.height ||
        math.max((a.sizeMm.width - b.sizeMm.width).abs(), (a.sizeMm.height - b.sizeMm.height).abs()) > 0.5;
  }

  /// A rotation or window change: the display info changes, so send it again while the link is ready.
  @override
  void didChangeMetrics() {
    if (_disposed || !_connected.value) return;
    final epoch = _linkEpoch;
    unawaited(_sendDisplayInfo(epoch));
  }

  /// Stops listening and releases the tracker.
  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _retryTimer?.cancel();
    if (_started) WidgetsBinding.instance.removeObserver(this);
    await _stateSubscription?.cancel();
    await _gazeSubscription?.cancel();
    try {
      await _client.dispose();
    } on Object catch (_) {
      // Never initialized: nothing to release.
    }
    _connected.dispose();
  }
}
