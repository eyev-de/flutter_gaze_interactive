//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import '../core/gaze_clock.dart';
import '../core/gaze_element_data.dart';
import 'gaze_diagnostic_sink.dart';
import 'gaze_sweep_stats.dart';

/// Detects "gaze arrives but no element is reachable" episodes: consecutive sweeps with at least one registered element but none reachable
/// (filtered by route, without bounds or throwing). Reports once an episode lasted 3 s, at most once per minute, and when it ended.
class GazeReachabilityTracker {
  /// Creates a tracker that reads [_stats] and emits to [_sink].
  GazeReachabilityTracker(this._sink, this._clock, this._stats);

  static const _reportAfterMs = 3000;
  static const _minReportGapMs = 60000;
  // Sweeps only run while gaze arrives: a longer pause between two unreachable sweeps restarts the episode instead of counting as one outage.
  static const _maxSweepGapMs = 1500;

  final GazeDiagnosticSink _sink;
  final GazeClock _clock;
  final GazeSweepStats _stats;
  int _startMs = -1;
  int _lastSweepMs = -1;
  bool _reported = false;
  int _lastReportMs = -1;

  /// Call at the end of every sweep. Cheap: integer compares only, strings are built when something is reported.
  void onSweepFinished(String currentRoute, List<GazeElementData> registered) {
    if (_stats.registered == 0) {
      // Nothing registered = nothing to reach: not the failure this detects.
      _startMs = -1;
      _reported = false;
      return;
    }
    final now = _clock.now();
    if (_stats.reachable > 0) {
      if (_startMs >= 0 && _reported) {
        _sink.emit('GazeInteractive: gaze elements reachable again after ${_seconds(now - _startMs)} s (route $currentRoute)');
      }
      _startMs = -1;
      _reported = false;
      return;
    }
    if (_startMs < 0 || now - _lastSweepMs > _maxSweepGapMs) {
      _startMs = now;
      _reported = false;
    }
    _lastSweepMs = now;
    if (_reported || now - _startMs < _reportAfterMs) return;
    if (_lastReportMs >= 0 && now - _lastReportMs < _minReportGapMs) return;
    _reported = true;
    _lastReportMs = now;
    final routes = <String?>{};
    for (final element in registered) {
      routes.add(element.route);
      if (routes.length >= 10) break;
    }
    _sink.emit(
      'GazeInteractive: gaze arrives but no element is reachable for ${_seconds(now - _startMs)} s '
      '(currentRoute $currentRoute, registered ${_stats.registered}, filtered by route ${_stats.filtered}, no bounds ${_stats.nullBounds}, '
      'errors ${_stats.errors}, element routes ${routes.toList()})',
    );
  }

  static String _seconds(int ms) => (ms / 1000).toStringAsFixed(1);
}
