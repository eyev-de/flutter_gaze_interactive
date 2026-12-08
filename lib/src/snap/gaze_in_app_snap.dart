//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../core/gaze_clock.dart';
import '../core/gaze_element_data.dart';
import '../diagnostics/gaze_error_reporter.dart';
import '../registry/gaze_element_registry.dart';
import '../settings/gaze_settings_controller.dart';
import 'gaze_snap_engine.dart';
import 'gaze_snap_target_builder.dart';
import 'gaze_snap_view_state.dart';
import 'gaze_target_lookup.dart';

/// The in-app snap runtime: feeds every gaze sample to a [GazeSnapEngine] over the targets of [GazeSnapTargetBuilder], activates the element whose
/// dwell completed and publishes what the pointer view draws ([view]).
class GazeInAppSnap {
  /// Creates the runtime. [engine] defaults to the in-app configuration.
  GazeInAppSnap({
    required this.targets,
    required GazeElementRegistry registry,
    required GazeSettingsController settings,
    required GazeErrorReporter errors,
    required GazeClock clock,
    GazeSnapEngine? engine,
  }) : engine = engine ?? GazeSnapEngine(),
       _registry = registry,
       _settings = settings,
       _errors = errors,
       _clock = clock;

  /// Builds the snap targets of a sample.
  final GazeSnapTargetBuilder targets;

  /// The engine. Dwell progress and the hold / recovery state live here.
  final GazeSnapEngine engine;

  /// What is currently drawn. Notifies only when a field changed.
  final ValueNotifier<GazeSnapViewState> view = ValueNotifier(const GazeSnapViewState());

  /// Whether a selectable that stays under the gaze fires again and again (after the recovery time).
  bool repeat = false;

  final GazeElementRegistry _registry;
  final GazeSettingsController _settings;
  final GazeErrorReporter _errors;
  final GazeClock _clock;
  GazeSnapTargetSet _current = GazeSnapTargetSet();
  int _fireTick = 0;
  bool _hasGaze = false;

  /// Feeds one gaze sample ([gaze] in global coordinates, clamped to the screen).
  void onGaze(Offset gaze) {
    _hasGaze = true;
    final now = _clock.now();
    _current = targets.build(gaze, heldId: engine.target?.id, exitRadius: engine.config.exitRadius);
    final settings = _settings.value;
    final update = engine.update(
      gaze: gaze,
      nowMs: now,
      targets: _current.targets,
      repeat: repeat,
      recoverMs: settings.recoverTime,
      reselectionAcceleration: settings.reselectionAcceleration,
    );
    final fire = update.fireReady;
    if (fire != null) {
      engine.commitFire(now);
      _fireTick++;
      final element = _current.elements[fire.id];
      // Never run the tap action inside the gaze callback chain, which can sit inside a frame: hop to a microtask.
      if (element != null) scheduleMicrotask(() => _activate(element));
    }
    final target = update.target;
    view.value = GazeSnapViewState(
      targetRect: target == null ? null : _current.visualRects[target.id] ?? target.bounds,
      rawGaze: gaze,
      progress: update.progress,
      fireTick: _fireTick,
      targetBorderRadius: target == null ? null : _current.elements[target.id]?.visualBorderRadius,
    );
  }

  /// Places the free ring at [position] (global) without running the engine: no target resolution, no dwell, nothing can fire. The pointer view uses
  /// it to show the ring at the view center before the first gaze sample; ignored once a gaze sample was fed.
  void placeRawGaze(Offset position) {
    if (_hasGaze) return;
    view.value = GazeSnapViewState(rawGaze: position, fireTick: _fireTick);
  }

  /// The gaze stream went silent: drops the held target (the last fire is kept, so the element does not fire again right away on re-entry).
  void gazeLost() {
    engine.gazeLost(_clock.now());
    _publishFree();
  }

  /// Drops everything (snap switched off, the app became inactive, the route changed).
  void reset() {
    engine.reset();
    _current = GazeSnapTargetSet();
    _publishFree();
  }

  void _publishFree() {
    final current = view.value;
    view.value = GazeSnapViewState(rawGaze: current.rawGaze, fireTick: _fireTick);
  }

  void _activate(GazeElementData element) {
    // The element may have vanished or turned non-interactive between the fire and this microtask.
    if (!_registry.contains(element) || !isGazeInteractive(element)) return;
    _errors.guard(element, 'onActivate', () => element.onActivate?.call());
  }
}
