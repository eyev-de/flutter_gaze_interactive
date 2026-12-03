//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../core/element_data.dart';
import '../core/element_type.dart';
import '../core/extensions.dart';
import '../state.dart';
import 'gaze_snap_engine.dart';
import 'gaze_snap_geometry.dart';
import 'gaze_snap_target.dart';

/// What the pointer view draws of the in-app snap: the snapped element, the raw gaze, the dwell progress and the fire counter. All coordinates are
/// global.
@immutable
class GazeSnapViewState {
  /// Creates a view state; the default is "nothing snapped".
  const GazeSnapViewState({this.targetRect, this.rawGaze = Offset.zero, this.progress = 0, this.fireTick = 0, this.targetBorderRadius});

  /// Global bounds of the snapped element (its visual box, not the gaze hit area), or null while nothing is snapped.
  final Rect? targetRect;

  /// The real (unsnapped) gaze point in global coordinates, clamped to the screen like the hit test point.
  final Offset rawGaze;

  /// Dwell progress of the snapped element, 0..1.
  final double progress;

  /// Counter that is bumped every time a snap dwell fired.
  final int fireTick;

  /// Corner radii of the snapped element's visual shape, or null when nothing is snapped or the shape is unknown.
  final BorderRadius? targetBorderRadius;

  @override
  bool operator ==(Object other) =>
      other is GazeSnapViewState &&
      other.targetRect == targetRect &&
      other.rawGaze == rawGaze &&
      other.progress == progress &&
      other.fireTick == fireTick &&
      other.targetBorderRadius == targetBorderRadius;

  @override
  int get hashCode => Object.hash(targetRect, rawGaze, progress, fireTick, targetBorderRadius);

  @override
  String toString() => 'GazeSnapViewState($targetRect, gaze: $rawGaze, progress: $progress, fireTick: $fireTick)';
}

/// The in-app snap runtime owned by `GazeInteractiveState`: turns the registered gaze selectables into snap targets, feeds every gaze sample to a
/// [GazeSnapEngine], activates the element whose dwell completed and publishes what the pointer view draws ([view]).
class GazeInAppSnap {
  /// Creates the runtime for [_state]. [nowMs] is the monotonic clock fed to the engine; [engine] defaults to the in-app configuration.
  GazeInAppSnap(this._state, {required this.nowMs, GazeSnapEngine? engine}) : engine = engine ?? GazeSnapEngine();

  final GazeInteractiveState _state;

  /// Monotonic milliseconds, replaceable in tests through `GazeInteractiveState.diagnosticNowMs`.
  final int Function() nowMs;

  /// The engine. Dwell progress and the hold / recovery state live here.
  final GazeSnapEngine engine;

  /// What is currently drawn. Notifies only when a field changed.
  final ValueNotifier<GazeSnapViewState> view = ValueNotifier(const GazeSnapViewState());

  int _fireTick = 0;
  // The visual rect and the element of every target of the last sample, by target id.
  final Map<String, GazeElementData> _elements = {};
  final Map<String, Rect> _visualRects = {};

  /// Feeds one gaze sample ([gaze] in global coordinates, clamped to the screen).
  void onGaze(Offset gaze) {
    final now = nowMs();
    final targets = _buildTargets(gaze);
    // Nothing to snap onto and nothing held: the settings are irrelevant, do not even touch them (the lazily created providers start timers).
    final idle = targets.isEmpty && engine.target == null;
    final ref = _state.ref;
    final update = engine.update(
      gaze: gaze,
      nowMs: now,
      targets: targets,
      repeat: _state.snapRepeat,
      recoverMs: idle ? 0 : ref.read(_state.recoverTime),
      reselectionAcceleration: idle ? 1 : ref.read(_state.reselectionAcceleration),
    );
    final fire = update.fireReady;
    if (fire != null) {
      engine.commitFire(now);
      _fireTick++;
      final element = _elements[fire.id];
      // Never run the tap action inside the gaze callback chain, which can sit inside a frame: hop to a microtask.
      if (element != null) scheduleMicrotask(() => _activate(element));
    }
    final target = update.target;
    view.value = GazeSnapViewState(
      targetRect: target == null ? null : _visualRects[target.id] ?? target.bounds,
      rawGaze: gaze,
      progress: update.progress,
      fireTick: _fireTick,
      targetBorderRadius: target == null ? null : _elements[target.id]?.visualBorderRadius,
    );
  }

  /// The gaze stream went silent: drops the held target (the last fire is kept, so the element does not fire again right away on re-entry).
  void gazeLost() {
    engine.gazeLost(nowMs());
    _publishFree();
  }

  /// Drops everything (snap switched off, the app became inactive, the route changed).
  void reset() {
    engine.reset();
    _elements.clear();
    _visualRects.clear();
    _publishFree();
  }

  void _publishFree() {
    final current = view.value;
    view.value = GazeSnapViewState(rawGaze: current.rawGaze, fireTick: _fireTick);
  }

  void _activate(GazeElementData element) {
    // The element may have vanished or turned non-interactive between the fire and this microtask.
    if (!_state.registeredElements.contains(element) || !_state.isGazeInteractive(element)) return;
    try {
      element.onActivate?.call();
    } catch (error, stackTrace) {
      _state.reportElementError(element, 'onActivate', error, stackTrace);
    }
  }

  /// Render objects on the hit-test path of one point, by point; cleared for every sample.

  /// Builds the snap targets for the sample at [gaze]. Only elements that can matter for THIS sample are considered: the ones whose gaze hit rect
  /// contains the gaze and the currently held one (within the exit radius, so the release hysteresis still works). Each of them is then verified to
  /// be really visible and on top there ([_isReachable]): registered elements keep their last cached bounds while their page is offstage (kept-alive
  /// tabs, an IndexedStack child, a route below an opaque route), so the bounds alone say nothing about whether the gaze can operate them.
  List<GazeSnapTarget> _buildTargets(Offset gaze) {
    _elements.clear();
    _visualRects.clear();
    final targets = <GazeSnapTarget>[];
    final route = _state.currentRoute;
    final filter = _state.routeFilter;
    final heldId = engine.target?.id;
    final exitRadius = engine.config.exitRadius;
    final rejected = kDebugMode && debugLogRejections ? <String>[] : null;
    for (final element in _state.registeredElements) {
      if (element.type != GazeElementType.selectable) continue;
      try {
        final itemRoute = element.route;
        final bounds = element.cachedBounds ?? element.key.globalPaintBounds;
        final under = rejected != null && bounds != null && bounds.contains(gaze);
        if (filter != null ? !filter(itemRoute, route) : (itemRoute != null && itemRoute != route)) {
          if (under) rejected.add('route item=$itemRoute current=$route');
          continue;
        }
        if (!_state.isGazeInteractive(element)) {
          if (under) rejected.add('not interactive route=$itemRoute');
          continue;
        }
        if (bounds == null || bounds.isEmpty || !bounds.isFinite) continue;
        final viewport = _state.snapViewport;
        if (viewport != null && !bounds.overlaps(viewport)) {
          if (under) rejected.add('outside viewport $viewport');
          continue;
        }
        final id = identityHashCode(element.key).toString();
        final hitRect = _state.gazeHitRect(element, bounds);
        final held = id == heldId;
        final distance = distanceToRectEdge(gaze, hitRect);
        if (distance > 0 && !(held && distance <= exitRadius)) continue;
        final unreachable = _unreachableReason(element);
        if (unreachable != null) {
          if (under) rejected.add('$unreachable route=$itemRoute bounds=$bounds');
          continue;
        }
        _elements[id] = element;
        _visualRects[id] = bounds;
        targets.add(
          GazeSnapTarget(
            id: id,
            bounds: hitRect,
            dwellMs: _state.dwellFor(element),
            group: element.dwellGroup,
            reselectable: element.reselectable,
            borderRadius: element.visualBorderRadius,
          ),
        );
      } catch (error, stackTrace) {
        _state.reportElementError(element, 'snap-target', error, stackTrace);
      }
    }
    if (rejected != null) _logRejections(rejected, targets.length);
    return targets;
  }

  /// Debug builds only: logs (rate limited) why elements under the gaze were not snap targets. Diagnostics for hosts, off by default.
  static bool debugLogRejections = false;
  int _lastRejectionLogMs = 0;
  String _lastRejectionLog = '';

  void _logRejections(List<String> rejected, int targetCount) {
    if (rejected.isEmpty) return;
    final line = '[snap-diag] targets=$targetCount rejected under gaze: ${rejected.join(' | ')}';
    final now = nowMs();
    if (line == _lastRejectionLog && now - _lastRejectionLogMs < 3000) return;
    if (now - _lastRejectionLogMs < 500) return;
    _lastRejectionLog = line;
    _lastRejectionLogMs = now;
    debugPrint(line);
  }

  /// Whether [element] is really on screen: its subtree is mounted, not paused ([TickerMode] - the switch an [Overlay] / [Navigator] turns off for
  /// a route below an opaque route) and every ancestor actually paints it ([RenderObject.paintsChild]: false for an [Offstage] subtree and the
  /// hidden children of an `IndexedStack`). Registered elements keep their last cached bounds while their page is offstage, so the bounds alone say
  /// nothing about whether the gaze can operate them.
  ///
  /// Deliberately no hit test: pointer widgets drawn on top of the gaze point (game sprites, the invisible pointer views of overlay windows) and
  /// IgnorePointer / click-through hosts would hide perfectly visible buttons from it.
  String? _unreachableReason(GazeElementData element) {
    final context = element.key.currentContext;
    if (context == null || !context.mounted) return 'unmounted';
    if (!TickerMode.getValuesNotifier(context).value.enabled) return 'tickerMode off';
    // The hidden children of an IndexedStack (and Visibility subtrees): their render parent still claims to paint them.
    if (!Visibility.of(context)) return 'Visibility hidden';
    RenderObject? child = context.findRenderObject();
    if (child == null || !child.attached) return 'no render object';
    var parent = child.parent;
    while (parent != null) {
      if (!parent.paintsChild(child!)) return 'not painted by ${parent.runtimeType}';
      child = parent;
      parent = parent.parent;
    }
    return null;
  }
}
