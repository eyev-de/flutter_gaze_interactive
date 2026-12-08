//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import '../core/extensions.dart';
import '../core/gaze_element_data.dart';
import '../core/gaze_element_type.enum.dart';
import '../core/gaze_pointer_util.dart';
import '../core/gaze_shape.dart';
import '../diagnostics/gaze_error_reporter.dart';
import '../diagnostics/gaze_reachability_tracker.dart';
import '../diagnostics/gaze_sweep_stats.dart';
import '../registry/gaze_element_registry.dart';
import '../routing/gaze_routing.dart';
import 'gaze_sweep_gate.dart';

/// Finds the registered elements the gaze pointer is looking at and calls their `onGazeEnter` / `onGazeLeave`.
///
/// Selectables are never entered: the snap runtime (or an external driver through `GazeElementData.onActivate`) owns them. They are only measured,
/// so the reachability diagnostics see them. Every other element is looked at when it belongs to the current route and overlaps the inner area of
/// the pointer (30% to 60% of its size, see [GazePointerUtil.computeFactor]).
class GazeHitTester {
  /// Creates a tester over [_registry].
  GazeHitTester(this._registry, this._routing, this._errors, this._tracker, this._stats);

  final GazeElementRegistry _registry;
  final GazeRouting _routing;
  final GazeErrorReporter _errors;
  final GazeReachabilityTracker _tracker;
  final GazeSweepStats _stats;
  final GazeSweepGate _gate = GazeSweepGate();

  /// The elements entered by the last sweep.
  final List<GazeElementData> current = [];

  /// Sweeps for a pointer of [size] centered at [position], unless the movement gate skips this sample.
  void onPointerMove(Offset position, Size size) {
    if (!_gate.shouldSweep(position)) return;
    final pointer = GazeShape(
      rect: Rect.fromCenter(center: position, width: size.width, height: size.height),
      borderRadius: BorderRadius.circular(size.width / 2),
    );
    sweep(pointer, _routing.currentRoute);
  }

  /// Enters the elements newly looked at by [pointer] on [currentRoute] and leaves the ones no longer looked at.
  void sweep(GazeShape pointer, String currentRoute) {
    _stats.reset(_registry.length);
    final lookedAt = <GazeElementData>[];
    for (final element in _registry.elements) {
      try {
        if (_isLookedAt(element, pointer, currentRoute)) lookedAt.add(element);
      } catch (error, stackTrace) {
        _errors.note(element, 'hit-test', error, stackTrace);
      }
    }
    final lookedAtKeys = {for (final element in lookedAt) element.key};
    current.removeWhere((element) {
      if (lookedAtKeys.contains(element.key)) return false;
      _errors.guard(element, 'onGazeLeave', () => element.onGazeLeave?.call());
      return true;
    });
    final currentKeys = {for (final element in current) element.key};
    for (final element in lookedAt) {
      if (currentKeys.contains(element.key)) continue;
      _errors.guard(element, 'onGazeEnter', () => element.onGazeEnter?.call());
      current.add(element);
    }
    _tracker.onSweepFinished(currentRoute, _registry.elements);
  }

  /// Leaves every entered element and makes the next sample sweep again, also under an unchanged gaze.
  void leaveAll() {
    for (final element in current) {
      _errors.guard(element, 'onGazeLeave', () => element.onGazeLeave?.call());
    }
    current.clear();
    forceNextSweep();
  }

  /// Makes the next sample sweep, bypassing the movement gate (elements moved, appeared or were left under a still gaze).
  void forceNextSweep() => _gate.reset();

  bool _isLookedAt(GazeElementData element, GazeShape pointer, String currentRoute) {
    // The cheapest check first: the route needs no RenderObject, so an element of another route is never measured (and never throws).
    if (!_routing.allows(element.route, currentRoute)) {
      _stats.filtered++;
      return false;
    }
    final bounds = element.cachedBounds ?? element.key.globalPaintBounds;
    if (bounds == null) {
      _stats.nullBounds++;
      return false;
    }
    _stats.reachable++;
    if (element.type == GazeElementType.selectable) return false;
    return GazeShape(rect: bounds).overlaps(pointer, factor: GazePointerUtil.computeFactor(size: pointer.rect.width));
  }
}
