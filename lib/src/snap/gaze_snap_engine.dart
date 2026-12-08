//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'gaze_snap_geometry.dart';
import 'gaze_snap_rearm.dart';
import 'gaze_snap_resolver.dart';
import 'gaze_snap_target.dart';

export 'gaze_snap_rearm.dart' show GazeSnapFire;

/// Tuning of the snap engine. The defaults are tuned for an overlay-style snap host; the units of the
/// distances are whatever the caller uses for the gaze, so the caller pre-scales dp values.
@immutable
class GazeSnapConfig {
  /// Creates a config; every value defaults to the overlay-tuned setting.
  const GazeSnapConfig({
    this.exitRadius = 24,
    this.containSwitchSamples = 3,
    this.nearestSwitchSamples = 2,
    this.nearestSwitchMargin = 16,
    this.freezeGapMs = 100,
    this.gazeLossMs = 500,
    this.repeatRecoverFactor = 0.5,
    this.fireClearSamples = 3,
    this.minDwellMs = 400,
    this.exitRadiusFor,
    this.resetDwellOnMove = true,
  });

  /// How far the gaze must move outside a held target's bounds before the snap releases (magnetic stickiness). Also the distance
  /// that counts as "the gaze left the spot of the last fire".
  final double exitRadius;

  /// Consecutive samples a candidate that contains the gaze must win before it steals the held target.
  final int containSwitchSamples;

  /// Consecutive samples a nearest (not containing) candidate must win before it steals the held target.
  final int nearestSwitchSamples;

  /// How much closer than the held target a nearest candidate must be to steal it. Not applied when the candidate is of a higher
  /// [GazeSnapTarget.priority] than the held target.
  final double nearestSwitchMargin;

  /// Gaze delivery gaps longer than this (a blink) are excluded from the dwell progress, in milliseconds.
  final int freezeGapMs;

  /// A gap longer than this between two samples (or a call of [GazeSnapEngine.gazeLost]) drops the held target, in milliseconds.
  final int gazeLossMs;

  /// Share of the recovery time a repeat on the same spot waits before its next full dwell.
  final double repeatRecoverFactor;

  /// Consecutive samples outside the spot of the last fire that clear it (and thereby re-arm the spot).
  final int fireClearSamples;

  /// Lower bound of a reselectable target's dwell once the reselection acceleration shortens it, in milliseconds.
  final int minDwellMs;

  /// Per-target release radius (the Android overlay releases small, margin-captured targets later). Null = [exitRadius] for all.
  final double Function(GazeSnapTarget target)? exitRadiusFor;

  /// Whether a held target whose refreshed bounds are no longer the same spot (see [isSameSnapSpot]) and no longer contain the gaze
  /// restarts its dwell. The overlay never does (an id that stays keeps its dwell); in-app targets that scroll away from under the gaze
  /// under the same id should - one that scrolls but stays under the gaze keeps its dwell (the snap follows it).
  final bool resetDwellOnMove;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GazeSnapConfig &&
          other.exitRadius == exitRadius &&
          other.containSwitchSamples == containSwitchSamples &&
          other.nearestSwitchSamples == nearestSwitchSamples &&
          other.nearestSwitchMargin == nearestSwitchMargin &&
          other.freezeGapMs == freezeGapMs &&
          other.gazeLossMs == gazeLossMs &&
          other.repeatRecoverFactor == repeatRecoverFactor &&
          other.fireClearSamples == fireClearSamples &&
          other.minDwellMs == minDwellMs &&
          other.exitRadiusFor == exitRadiusFor &&
          other.resetDwellOnMove == resetDwellOnMove;

  @override
  int get hashCode => Object.hash(
    exitRadius,
    containSwitchSamples,
    nearestSwitchSamples,
    nearestSwitchMargin,
    freezeGapMs,
    gazeLossMs,
    repeatRecoverFactor,
    fireClearSamples,
    minDwellMs,
    exitRadiusFor,
    resetDwellOnMove,
  );
}

/// What one [GazeSnapEngine.update] decided.
@immutable
class GazeSnapUpdate {
  /// Creates an update result.
  const GazeSnapUpdate({required this.target, required this.progress, required this.pinned, required this.fireReady, required this.targetChanged});

  /// The held target after this update (with its refreshed bounds), or null when nothing is snapped.
  final GazeSnapTarget? target;

  /// Dwell progress of [target], 0..1 (0 without a target and while a fired spot is held or recovering).
  final double progress;

  /// Where the pointer should be: the center of [target] when snapped, the raw gaze otherwise.
  final Offset pinned;

  /// Non-null exactly in the update in which the dwell reached 1.0 and a fire is due. The caller then confirms with
  /// [GazeSnapEngine.commitFire] or drops it with [GazeSnapEngine.cancelFire].
  final GazeSnapTarget? fireReady;

  /// Whether the held target's id differs from the one held before this update (entered, left, switched or migrated).
  final bool targetChanged;
}

/// Pure snap-to-item state machine: resolves the gaze to a target, holds it with hysteresis and runs its dwell.
///
/// Contains pure logic only (no timers, no clocks, no platform code): the caller passes the time and the target list with every sample and acts
/// on the result. One instance holds the state of one snap session; [reset] closes it.
class GazeSnapEngine {
  /// Creates an engine with [config] and [resolver].
  GazeSnapEngine({this.config = const GazeSnapConfig(), this.resolver = const GazeRectSnapResolver()});

  /// Tuning of the engine.
  final GazeSnapConfig config;

  /// Candidate resolution for a gaze point.
  final GazeSnapResolver resolver;

  GazeSnapTarget? _target;
  int _enteredAtMs = 0;
  int _frozenMs = 0;
  int? _lastSampleMs;
  double _progress = 0;
  bool _awaitingCommit = false;
  double _reselectionAcceleration = 1;
  int? _reselectDwellMs;
  GazeSnapFire? _lastFire;
  int _lastFireOutsideSamples = 0;
  String? _pendingId;
  int _pendingCount = 0;

  /// The currently held target, or null.
  GazeSnapTarget? get target => _target;

  /// Dwell progress of the held target, 0..1.
  double get progress => _progress;

  /// The last dwell that fired (see [commitFire]); cleared once the gaze left its spot for [GazeSnapConfig.fireClearSamples] samples
  /// and by [reset]. Kept across [gazeLost], [cancelFire] and target changes within the same spot.
  GazeSnapFire? get lastFire => _lastFire;

  /// Feeds one gaze sample taken at [nowMs] against the current [targets] and returns the decision.
  ///
  /// [repeat] is the "repeat selection while looking" setting and [recoverMs] the selection recovery time (both only matter for
  /// non-reselectable targets that fired before). [reselectionAcceleration] scales the dwell of the next fire of a reselectable
  /// target (1.0 = unchanged, below 1.0 = faster, floored at [GazeSnapConfig.minDwellMs]).
  GazeSnapUpdate update({
    required Offset gaze,
    required int nowMs,
    required List<GazeSnapTarget> targets,
    required bool repeat,
    required int recoverMs,
    double reselectionAcceleration = 1,
  }) {
    final previousId = _target?.id;
    _reselectionAcceleration = reselectionAcceleration;

    // A delivery gap longer than the loss grace is a fresh start (overlay: the gaze idle timer drops the held target).
    final lastSample = _lastSampleMs;
    if (lastSample != null && nowMs - lastSample > config.gazeLossMs) _exit();

    // Blink freeze (overlay _apply): a delivery gap must not count towards the dwell - add it to the frozen time.
    if (_target != null && lastSample != null) {
      final gapMs = nowMs - lastSample;
      if (gapMs > config.freezeGapMs) _frozenMs += gapMs;
    }
    _trackLastFire(gaze);
    _lastSampleMs = nowMs;

    _refreshHeld(targets, nowMs, gaze);
    _resolveAndTransition(gaze, targets, nowMs);
    final fireReady = _updateDwell(nowMs: nowMs, repeat: repeat, recoverMs: recoverMs);

    final target = _target;
    return GazeSnapUpdate(
      target: target,
      progress: _progress,
      pinned: target != null ? target.bounds.center : gaze,
      fireReady: fireReady,
      targetChanged: previousId != target?.id,
    );
  }

  /// Confirms the fire announced by [GazeSnapUpdate.fireReady] (or any fire of the held target) at [nowMs]: remembers its spot for the
  /// re-arm rules and restarts the next dwell from now. For a reselectable target the next dwell starts immediately and lasts
  /// max([GazeSnapConfig.minDwellMs], previous dwell * reselection acceleration). Does nothing without a held target.
  void commitFire(int nowMs) {
    final target = _target;
    if (target == null) return;
    if (target.reselectable) {
      final next = (_effectiveDwellMs(target) * _reselectionAcceleration).round();
      _reselectDwellMs = next < config.minDwellMs ? config.minDwellMs : next;
    }
    _lastFire = (id: target.id, bounds: target.bounds, group: target.group, atMs: nowMs);
    _lastFireOutsideSamples = 0;
    _enteredAtMs = nowMs;
    _frozenMs = 0;
    _progress = 0;
    _awaitingCommit = false;
  }

  /// Drops the target of a pending fire without firing (the Android pre-click guard found it gone): the held target is exited; the
  /// caller should leave it out of the next target list. [lastFire] is kept.
  void cancelFire() => _exit();

  /// Drops everything, [lastFire] included (the snap gate closed).
  void reset() {
    _exit();
    _lastFire = null;
    _lastFireOutsideSamples = 0;
    _lastSampleMs = null;
  }

  /// The gaze stream went silent for [GazeSnapConfig.gazeLossMs] (or the tracker disconnected): exits the held target and keeps
  /// [lastFire], so an element that re-enters at the same spot stays held / in recovery. [nowMs] is the time of the detection.
  void gazeLost(int nowMs) {
    _exit();
    _lastSampleMs = null;
  }

  /// Overlay _trackLastFire: counts consecutive raw samples outside the last fire's spot and clears it at fireClearSamples.
  void _trackLastFire(Offset gaze) {
    final last = _lastFire;
    if (last == null) return;
    if (gazeLeftSnapFire(gaze: gaze, last: last, exitRadius: config.exitRadius)) {
      if (++_lastFireOutsideSamples >= config.fireClearSamples) {
        _lastFire = null;
        _lastFireOutsideSamples = 0;
      }
    } else {
      _lastFireOutsideSamples = 0;
    }
  }

  /// Refreshes the held target from the new list (overlay _applyNodes): same id -> new bounds, dwell kept; id vanished -> migrate to
  /// the same logical element (_findMigratedNode) keeping the dwell, else exit.
  void _refreshHeld(List<GazeSnapTarget> targets, int nowMs, Offset gaze) {
    final held = _target;
    if (held == null) return;
    GazeSnapTarget? same;
    for (final t in targets) {
      if (t.id == held.id) {
        same = t;
        break;
      }
    }
    if (same != null) {
      _target = same;
      // A target that moved (scrolled) but still lies under the gaze is the button the user is looking at: the snap follows it and
      // the dwell keeps running. Only one that moved away from under the gaze starts over.
      if (config.resetDwellOnMove && !_sameSpotAsHeld(same, held) && !same.bounds.contains(gaze)) _beginEntry(same, nowMs);
      return;
    }
    final migrated = _findMigrated(held, targets);
    if (migrated != null) {
      // Overlay _setTargetRect(preserveDwell: true): the dwell keeps running under the new id.
      _target = migrated;
    } else {
      _exit();
    }
  }

  bool _sameSpotAsHeld(GazeSnapTarget next, GazeSnapTarget held) =>
      isSameSnapSpot(bounds: next.bounds, group: next.group, last: (id: held.id, bounds: held.bounds, group: held.group, atMs: 0));

  /// Overlay _findMigratedNode: the new target with the same non-null matchKey whose bounds overlap the held ones the most
  /// (IoU >= 0.5), or null. Deliberately conservative - a wrong match would carry a nearly finished dwell onto another element.
  GazeSnapTarget? _findMigrated(GazeSnapTarget held, List<GazeSnapTarget> targets) {
    final key = held.matchKey;
    if (key == null) return null;
    GazeSnapTarget? best;
    var bestIou = -1.0;
    for (final t in targets) {
      if (t.matchKey != key) continue;
      final iou = rectIntersectionOverUnion(t.bounds, held.bounds);
      if (iou >= 0.5 && iou > bestIou) {
        bestIou = iou;
        best = t;
      }
    }
    return best;
  }

  /// Overlay _resolveAndTransition: enter / exit / switch hysteresis against the resolved candidate.
  void _resolveAndTransition(Offset gaze, List<GazeSnapTarget> targets, int nowMs) {
    final held = _target;
    final best = resolver.resolve(gaze, targets, heldId: held?.id);

    if (held == null) {
      if (best != null) _setTarget(best.target, nowMs);
      return;
    }
    final exitRadius = config.exitRadiusFor?.call(held) ?? config.exitRadius;

    if (best == null) {
      if (distanceToRectEdge(gaze, held.bounds) > exitRadius) {
        _exit();
      } else {
        _clearPending();
      }
      return;
    }

    if (best.target.id == held.id) {
      _setTarget(best.target, nowMs);
      return;
    }

    // A different candidate: every switch must win consecutive passes first (a pass resolving back to the held target resets the
    // streak in _setTarget), otherwise gaze jitter between adjacent targets flips the winner every sample.
    if (_pendingId == best.target.id) {
      _pendingCount++;
    } else {
      _pendingId = best.target.id;
      _pendingCount = 1;
    }

    // A direct hit still switches fast, just not on a single sample.
    if (best.isContained) {
      if (_pendingCount >= config.containSwitchSamples) _setTarget(best.target, nowMs);
      return;
    }

    // A nearest candidate must additionally be clearly closer than the held target. A higher tier (overlay menu bar candidate over a
    // held node) skips the margin - the bar is preferred over content behind it.
    final d = distanceToRectEdge(gaze, held.bounds);
    final margin = best.target.priority > held.priority ? 0.0 : config.nearestSwitchMargin;
    if (_pendingCount >= config.nearestSwitchSamples && best.distance + margin < d) _setTarget(best.target, nowMs);
  }

  /// Overlay _setTargetRect: enters, switches to or refreshes the held target.
  void _setTarget(GazeSnapTarget target, int nowMs) {
    final previous = _target;
    if (previous == null || previous.id != target.id) _beginEntry(target, nowMs);
    _target = target;
    _clearPending();
  }

  /// A fresh dwell on [target]: dwell clock restarted, a pending fire dropped, and the last fire cleared unless [target] is still its
  /// spot (committing to another element re-arms the one that fired; a re-entry at the same spot keeps it).
  void _beginEntry(GazeSnapTarget target, int nowMs) {
    _enteredAtMs = nowMs;
    _frozenMs = 0;
    _progress = 0;
    _awaitingCommit = false;
    _reselectDwellMs = null;
    final last = _lastFire;
    if (last != null && !isSameSnapSpot(bounds: target.bounds, group: target.group, last: last)) {
      _lastFire = null;
      _lastFireOutsideSamples = 0;
    }
  }

  /// Overlay _exit: [_lastFire] stays so an evicted element that re-enters at the same spot remains held / in recovery.
  void _exit() {
    _target = null;
    _clearPending();
    _frozenMs = 0;
    _progress = 0;
    _awaitingCommit = false;
    _reselectDwellMs = null;
  }

  void _clearPending() {
    _pendingId = null;
    _pendingCount = 0;
  }

  int _effectiveDwellMs(GazeSnapTarget target) => target.reselectable ? (_reselectDwellMs ?? target.dwellMs) : target.dwellMs;

  /// Overlay _updateDwell: pure time-on-target, clocked by the samples. Returns the target when its dwell completed in this update.
  GazeSnapTarget? _updateDwell({required int nowMs, required bool repeat, required int recoverMs}) {
    final target = _target;
    if (target == null) {
      _progress = 0;
      return null;
    }
    final int? base;
    if (target.reselectable) {
      // Keyboard-key style: the next dwell runs right from entry / the last commit, no recovery or hold.
      base = _enteredAtMs;
    } else {
      final last = _lastFire;
      final sameSpot = last != null && isSameSnapSpot(bounds: target.bounds, group: target.group, last: last);
      base = snapDwellStartMs(
        enteredAtMs: _enteredAtMs,
        last: last,
        sameSpot: sameSpot,
        repeat: repeat,
        recoverMs: recoverMs,
        repeatRecoverFactor: config.repeatRecoverFactor,
      );
    }
    if (base == null) {
      _progress = 0;
      return null;
    }
    if (_awaitingCommit) {
      _progress = 1;
      return null;
    }
    final dwellMs = _effectiveDwellMs(target);
    _progress = dwellMs <= 0 ? 1.0 : ((nowMs - (base + _frozenMs)) / dwellMs).clamp(0.0, 1.0);
    if (_progress >= 1.0) {
      _awaitingCommit = true;
      return target;
    }
    return null;
  }
}
