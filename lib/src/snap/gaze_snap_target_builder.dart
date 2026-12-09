//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../core/extensions.dart';
import '../core/gaze_clock.dart';
import '../core/gaze_element_data.dart';
import '../core/gaze_element_type.enum.dart';
import '../diagnostics/gaze_error_reporter.dart';
import '../registry/gaze_element_registry.dart';
import '../routing/gaze_routing.dart';
import '../settings/gaze_settings_controller.dart';
import 'gaze_snap_geometry.dart';
import 'gaze_snap_target.dart';
import 'gaze_target_lookup.dart';
import 'gaze_visibility_check.dart';

/// The snap targets of one gaze sample with the element and the visual rect behind every target id.
class GazeSnapTargetSet {
  /// Creates a set; the default is empty.
  GazeSnapTargetSet({this.targets = const [], this.elements = const {}, this.visualRects = const {}});

  /// The targets handed to the snap engine.
  final List<GazeSnapTarget> targets;

  /// The element of every target, by target id.
  final Map<String, GazeElementData> elements;

  /// The visual bounds of every target (not the gaze hit rect), by target id.
  final Map<String, Rect> visualRects;
}

/// Turns the registered gaze selectables into snap targets for one gaze sample.
///
/// Only elements that can matter for THIS sample are considered: the ones whose gaze hit rect contains the gaze and the currently held one (within
/// the exit radius, so the release hysteresis still works). Each of them is then verified to be really visible (see [gazeUnreachableReason]).
class GazeSnapTargetBuilder {
  /// Creates a builder over [_registry].
  GazeSnapTargetBuilder(this._registry, this._routing, this._settings, this._errors, this._clock);

  /// Debug builds only: log (rate limited) why elements under the gaze were rejected as snap targets. Diagnostics for hosts, off by default.
  static bool debugLogRejections = false;

  final GazeElementRegistry _registry;
  final GazeRouting _routing;
  final GazeSettingsController _settings;
  final GazeErrorReporter _errors;
  final GazeClock _clock;

  /// The screen rect the targets are restricted to (set by the pointer view); null = no restriction.
  Rect? viewport;

  int _lastRejectionLogMs = 0;
  String _lastRejectionLog = '';

  /// Builds the targets for the sample at [gaze]; [heldId] is the currently held target and [exitRadius] the engine's release radius.
  GazeSnapTargetSet build(Offset gaze, {required String? heldId, required double exitRadius}) {
    final targets = <GazeSnapTarget>[];
    final elements = <String, GazeElementData>{};
    final visualRects = <String, Rect>{};
    final route = _routing.currentRoute;
    final rejected = kDebugMode && debugLogRejections ? <String>[] : null;
    for (final element in _registry.elements) {
      if (element.type != GazeElementType.selectable) continue;
      try {
        final bounds = element.cachedBounds ?? element.key.globalPaintBounds;
        final under = rejected != null && bounds != null && bounds.contains(gaze);
        if (!_routing.allows(element.route, route)) {
          if (under) rejected.add('route item=${element.route} current=$route');
          continue;
        }
        if (!isGazeInteractive(element)) {
          if (under) rejected.add('not interactive route=${element.route}');
          continue;
        }
        if (bounds == null || bounds.isEmpty || !bounds.isFinite) continue;
        final screen = viewport;
        if (screen != null && !bounds.overlaps(screen)) {
          if (under) rejected.add('outside viewport $screen');
          continue;
        }
        final id = identityHashCode(element.key).toString();
        final hitRect = gazeHitRect(element, bounds);
        final distance = distanceToRectEdge(gaze, hitRect);
        if (distance > 0 && !(id == heldId && distance <= exitRadius)) continue;
        final unreachable = gazeUnreachableReason(element);
        if (unreachable != null) {
          if (under) rejected.add('$unreachable route=${element.route} bounds=$bounds');
          continue;
        }
        elements[id] = element;
        visualRects[id] = bounds;
        targets.add(
          GazeSnapTarget(
            id: id,
            bounds: hitRect,
            dwellMs: _settings.value.dwellMsFor(element.dwellGroup, overrideMs: element.dwellMs),
            group: element.dwellGroup,
            reselectable: element.reselectable,
            borderRadius: element.visualBorderRadius,
          ),
        );
      } catch (error, stackTrace) {
        _errors.note(element, 'snap-target', error, stackTrace);
      }
    }
    if (rejected != null) _logRejections(rejected, targets.length);
    return GazeSnapTargetSet(targets: targets, elements: elements, visualRects: visualRects);
  }

  void _logRejections(List<String> rejected, int targetCount) {
    if (rejected.isEmpty) return;
    final line = '[snap-diag] targets=$targetCount rejected under gaze: ${rejected.join(' | ')}';
    final now = _clock.now();
    if (line == _lastRejectionLog && now - _lastRejectionLogMs < 3000) return;
    if (now - _lastRejectionLogMs < 500) return;
    _lastRejectionLog = line;
    _lastRejectionLogMs = now;
    debugPrint(line);
  }
}
