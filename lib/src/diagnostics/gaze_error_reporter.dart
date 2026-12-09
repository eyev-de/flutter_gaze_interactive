//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import '../core/gaze_clock.dart';
import '../core/gaze_element_data.dart';
import 'gaze_diagnostic_sink.dart';
import 'gaze_sweep_stats.dart';

/// Reports errors thrown by gaze elements and their callbacks, rate limited.
///
/// Per window of 10 s the first error of an element key not seen before is reported (with error and stack trace) while the window has room for it
/// (3 new keys - a whole broken subtree must not log one stack trace per element on every page change); a repeated error only as the first report
/// of a window. Everything else is counted and carried by the next report.
class GazeErrorReporter {
  /// Creates a reporter that emits to [_sink] and counts into [_stats].
  GazeErrorReporter(this._sink, this._clock, this._stats);

  static const _windowMs = 10000;
  static const _maxNewKeysPerWindow = 3;
  static const _maxTrackedKeys = 200;

  final GazeDiagnosticSink _sink;
  final GazeClock _clock;
  final GazeSweepStats _stats;
  final Set<Object> _erroredKeys = {};
  int _windowStartMs = -1;
  int _reportsInWindow = 0;
  int _suppressed = 0;

  /// Runs [body]; an error is reported as [phase] of [element] (may be null) and never rethrown.
  void guard(GazeElementData? element, String phase, void Function() body) {
    try {
      body();
    } catch (error, stackTrace) {
      note(element, phase, error, stackTrace);
    }
  }

  /// Records an error of [element] (may be null) in [phase] and reports it rate limited.
  void note(GazeElementData? element, String phase, Object error, StackTrace stackTrace) {
    _stats.errors++;
    final now = _clock.now();
    final key = element?.key;
    final isNew = key != null && _erroredKeys.add(key);
    if (_erroredKeys.length > _maxTrackedKeys) _erroredKeys.clear();
    if (_windowStartMs < 0 || now - _windowStartMs >= _windowMs) {
      _windowStartMs = now;
      _reportsInWindow = 0;
    }
    if (_reportsInWindow >= (isNew ? _maxNewKeysPerWindow : 1)) {
      _suppressed++;
      return;
    }
    _reportsInWindow++;
    final suppressed = _suppressed;
    _suppressed = 0;
    _sink.emit(
      'GazeInteractive: element error in $phase (type ${element?.type.name}, route ${element?.route}, treated as not looked at)'
      '${suppressed > 0 ? ', $suppressed further errors suppressed since the last report' : ''}',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
