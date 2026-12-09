//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui';

import 'package:flutter/painting.dart' show BorderRadius;
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/snap/gaze_snap_engine.dart';
import 'package:gaze_interactive/src/snap/gaze_snap_resolver.dart';
import 'package:gaze_interactive/src/snap/gaze_snap_target.dart';

const _boundsA = Rect.fromLTRB(0, 0, 100, 100);
const _boundsB = Rect.fromLTRB(100, 0, 200, 100);
const _inA = Offset(50, 50);
const _inB = Offset(150, 50);

GazeSnapTarget _t(String id, Rect bounds, {int dwellMs = 1000, int priority = 0, Object? group, bool reselectable = false, String? matchKey}) =>
    GazeSnapTarget(id: id, bounds: bounds, dwellMs: dwellMs, priority: priority, group: group, reselectable: reselectable, matchKey: matchKey);

/// Feeds exactly one sample with the fixture defaults (repeat off, 800 ms recovery), whatever the gap to the previous one.
GazeSnapUpdate _raw(
  GazeSnapEngine engine,
  Offset gaze,
  int nowMs,
  List<GazeSnapTarget> targets, {
  bool repeat = false,
  int recoverMs = 800,
  double acceleration = 1,
}) {
  _lastMs[engine] = nowMs;
  return engine.update(gaze: gaze, nowMs: nowMs, targets: targets, repeat: repeat, recoverMs: recoverMs, reselectionAcceleration: acceleration);
}

final _lastMs = Expando<int>();

/// Like [_raw], but a gap above the blink threshold is filled with a sample every 50 ms first (a steadily delivering tracker). A fire
/// that became ready in a filled-in sample is reported by the returned update.
GazeSnapUpdate _step(
  GazeSnapEngine engine,
  Offset gaze,
  int nowMs,
  List<GazeSnapTarget> targets, {
  bool repeat = false,
  int recoverMs = 800,
  double acceleration = 1,
}) {
  final previous = _lastMs[engine];
  GazeSnapTarget? ready;
  if (previous != null && nowMs - previous > 100) {
    for (var t = previous + 50; t < nowMs; t += 50) {
      ready ??= _raw(engine, gaze, t, targets, repeat: repeat, recoverMs: recoverMs, acceleration: acceleration).fireReady;
    }
  }
  final u = _raw(engine, gaze, nowMs, targets, repeat: repeat, recoverMs: recoverMs, acceleration: acceleration);
  if (ready == null || u.fireReady != null) return u;
  return GazeSnapUpdate(target: u.target, progress: u.progress, pinned: u.pinned, fireReady: ready, targetChanged: u.targetChanged);
}

/// Feeds samples every [stepMs] from [fromMs] to [toMs] (inclusive) and returns the last update.
GazeSnapUpdate _run(
  GazeSnapEngine engine,
  Offset gaze,
  List<GazeSnapTarget> targets, {
  required int fromMs,
  required int toMs,
  int stepMs = 50,
  bool repeat = false,
  int recoverMs = 800,
  double acceleration = 1,
}) {
  late GazeSnapUpdate last;
  for (var t = fromMs; t <= toMs; t += stepMs) {
    last = _step(engine, gaze, t, targets, repeat: repeat, recoverMs: recoverMs, acceleration: acceleration);
  }
  return last;
}

void main() {
  final a = _t('a', _boundsA);
  final b = _t('b', _boundsB);

  group('enter and pin', () {
    test('no target in reach: raw gaze, no target', () {
      final engine = GazeSnapEngine();
      final u = _step(engine, const Offset(500, 500), 1000, [a, b]);
      expect(u.target, isNull);
      expect(u.pinned, const Offset(500, 500));
      expect(u.progress, 0);
      expect(u.fireReady, isNull);
      expect(u.targetChanged, isFalse);
    });

    test('gaze inside a target enters it and pins to its center', () {
      final engine = GazeSnapEngine();
      final u = _step(engine, const Offset(20, 30), 1000, [a, b]);
      expect(u.target?.id, 'a');
      expect(u.pinned, _boundsA.center);
      expect(u.progress, 0);
      expect(u.targetChanged, isTrue);
      expect(engine.target?.id, 'a');
      // The next sample on the same target is no change.
      expect(_step(engine, const Offset(21, 30), 1050, [a, b]).targetChanged, isFalse);
    });

    test('entering a target in the first sample starts its dwell there', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      expect(_step(engine, _inA, 1500, [a]).progress, closeTo(0.5, 1e-9));
    });
  });

  group('progress math', () {
    test('progress = elapsed / dwell, clamped to 0..1', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      expect(_step(engine, _inA, 1050, [a]).progress, closeTo(0.05, 1e-9));
      expect(_step(engine, _inA, 1100, [a]).progress, closeTo(0.1, 1e-9));
      expect(_run(engine, _inA, [a], fromMs: 1150, toMs: 1750).progress, closeTo(0.75, 1e-9));
      expect(_step(engine, _inA, 2000, [a]).progress, 1.0);
      expect(_step(engine, _inA, 2050, [a]).progress, 1.0);
    });

    test('the dwell length follows the refreshed target', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      final faster = _t('a', _boundsA, dwellMs: 500);
      expect(_step(engine, _inA, 1250, [faster]).progress, closeTo(0.5, 1e-9));
    });

    test('a zero dwell completes at once', () {
      final engine = GazeSnapEngine();
      final u = _step(engine, _inA, 1000, [_t('a', _boundsA, dwellMs: 0)]);
      expect(u.progress, 1);
      expect(u.fireReady?.id, 'a');
    });
  });

  group('two-phase fire', () {
    test('fireReady is returned once, progress stays 1 until commit or cancel', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      expect(_run(engine, _inA, [a], fromMs: 1050, toMs: 1950).fireReady, isNull);
      final ready = _step(engine, _inA, 2000, [a]);
      expect(ready.fireReady?.id, 'a');
      expect(ready.progress, 1);
      for (var t = 2050; t <= 3000; t += 50) {
        final u = _step(engine, _inA, t, [a]);
        expect(u.fireReady, isNull);
        expect(u.progress, 1);
      }
      expect(engine.progress, 1);
    });

    test('progress stays 1 while pending even across a blink gap', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      _run(engine, _inA, [a], fromMs: 1050, toMs: 2000);
      final u = _raw(engine, _inA, 2300, [a]);
      expect(u.progress, 1);
      expect(u.fireReady, isNull);
    });

    test('commitFire records lastFire and restarts the dwell', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      final ready = _run(engine, _inA, [a], fromMs: 1050, toMs: 2000);
      expect(ready.fireReady, isNotNull);
      expect(engine.lastFire, isNull);
      engine.commitFire(2000);
      expect(engine.lastFire, (id: 'a', bounds: _boundsA, group: null, atMs: 2000));
      expect(engine.progress, 0);
      // Repeat on, recovery 0: the next dwell runs from the commit.
      expect(_step(engine, _inA, 2500, [a], repeat: true, recoverMs: 0).progress, closeTo(0.5, 1e-9));
      expect(_step(engine, _inA, 3000, [a], repeat: true, recoverMs: 0).fireReady?.id, 'a');
    });

    test('cancelFire exits the target and keeps nothing pending', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      _run(engine, _inA, [a], fromMs: 1050, toMs: 2000);
      engine.cancelFire();
      expect(engine.target, isNull);
      expect(engine.progress, 0);
      expect(engine.lastFire, isNull);
      // The caller leaves the gone target out: nothing to snap to, the pinned gaze is the raw one.
      final u = _step(engine, _inA, 2050, const []);
      expect(u.target, isNull);
      expect(u.pinned, _inA);
      expect(u.fireReady, isNull);
    });

    test('cancelFire keeps an earlier lastFire', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      _run(engine, _inA, [a], fromMs: 1050, toMs: 2000);
      engine.commitFire(2000);
      engine.cancelFire();
      expect(engine.lastFire?.atMs, 2000);
    });

    test('commitFire without a target does nothing', () {
      final engine = GazeSnapEngine()..commitFire(1000);
      expect(engine.lastFire, isNull);
    });

    test('a switch while a fire is pending drops it', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a, b]);
      _run(engine, _inA, [a, b], fromMs: 1050, toMs: 2000);
      _run(engine, _inB, [a, b], fromMs: 2050, toMs: 2100);
      final u = _step(engine, _inB, 2150, [a, b]);
      expect(u.target?.id, 'b');
      expect(u.progress, 0);
      expect(u.fireReady, isNull);
    });
  });

  group('exit radius', () {
    test('holds within the exit radius and releases beyond it', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      expect(_step(engine, const Offset(120, 50), 1050, [a]).target?.id, 'a');
      expect(_step(engine, const Offset(124, 50), 1100, [a]).target?.id, 'a');
      final u = _step(engine, const Offset(125, 50), 1150, [a]);
      expect(u.target, isNull);
      expect(u.pinned, const Offset(125, 50));
      expect(u.targetChanged, isTrue);
      expect(u.progress, 0);
    });

    test('a held target keeps its dwell while the gaze is within the exit radius', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      _step(engine, const Offset(110, 50), 1500, [a]);
      expect(_step(engine, _inA, 1600, [a]).progress, closeTo(0.6, 1e-9));
    });

    test('exitRadiusFor gives a target its own release radius', () {
      final engine = GazeSnapEngine(config: GazeSnapConfig(exitRadiusFor: (t) => t.id == 'a' ? 60 : 10));
      _step(engine, _inA, 1000, [a, b]);
      expect(_step(engine, const Offset(150, 50), 1050, [a]).target?.id, 'a'); // 50 right of the edge, radius 60
      expect(_step(engine, const Offset(161, 50), 1100, [a]).target, isNull);

      final small = GazeSnapEngine(config: GazeSnapConfig(exitRadiusFor: (t) => 10));
      _step(small, _inA, 1000, [a]);
      expect(_step(small, const Offset(115, 50), 1050, [a]).target, isNull);
    });
  });

  group('switch hysteresis', () {
    test('a containing candidate needs containSwitchSamples consecutive samples', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a, b]);
      expect(_step(engine, _inB, 1050, [a, b]).target?.id, 'a');
      expect(_step(engine, _inB, 1100, [a, b]).target?.id, 'a');
      final u = _step(engine, _inB, 1150, [a, b]);
      expect(u.target?.id, 'b');
      expect(u.targetChanged, isTrue);
      expect(u.pinned, _boundsB.center);
      expect(u.progress, 0);
    });

    test('a pass resolving back to the held target resets the streak', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a, b]);
      _step(engine, _inB, 1050, [a, b]);
      _step(engine, _inB, 1100, [a, b]);
      _step(engine, _inA, 1150, [a, b]);
      expect(_step(engine, _inB, 1200, [a, b]).target?.id, 'a');
      expect(_step(engine, _inB, 1250, [a, b]).target?.id, 'a');
      expect(_step(engine, _inB, 1300, [a, b]).target?.id, 'b');
    });

    test('a switch restarts the dwell on the new target', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a, b]);
      _step(engine, _inA, 1600, [a, b]);
      _run(engine, _inB, [a, b], fromMs: 1650, toMs: 1750);
      expect(engine.target?.id, 'b');
      expect(_step(engine, _inB, 2250, [a, b]).progress, closeTo(0.5, 1e-9));
    });

    test('a changing candidate restarts the streak', () {
      final c = _t('c', const Rect.fromLTRB(200, 0, 300, 100));
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a, b, c]);
      _step(engine, _inB, 1050, [a, b, c]);
      _step(engine, _inB, 1100, [a, b, c]);
      _step(engine, const Offset(250, 50), 1150, [a, b, c]);
      expect(_step(engine, _inB, 1200, [a, b, c]).target?.id, 'a');
    });

    group('nearest candidates', () {
      const resolver = GazeRectSnapResolver(maxRadius: 30);
      // Gap of 20 between the targets: a nearest candidate can be at most 10 closer than the held target.
      final left = _t('left', const Rect.fromLTRB(0, 0, 100, 100));
      final right = _t('right', const Rect.fromLTRB(120, 0, 220, 100));
      const midLeft = Offset(105, 50); // 5 from left, 15 from right
      const midRight = Offset(118, 50); // 18 from left, 2 from right

      test('needs nearestSwitchSamples samples and a clear margin', () {
        final engine = GazeSnapEngine(resolver: resolver);
        _step(engine, const Offset(50, 50), 1000, [left, right]);
        // Right is only 2 away vs 18: 2 + 16 < 18 is false -> never switches with the default margin 16.
        for (var t = 1050; t <= 1500; t += 50) {
          expect(_step(engine, midRight, t, [left, right]).target?.id, 'left');
        }
      });

      test('switches on the second sample once the margin is cleared', () {
        final engine = GazeSnapEngine(config: const GazeSnapConfig(nearestSwitchMargin: 10), resolver: resolver);
        _step(engine, const Offset(50, 50), 1000, [left, right]);
        expect(_step(engine, midRight, 1050, [left, right]).target?.id, 'left');
        expect(_step(engine, midRight, 1100, [left, right]).target?.id, 'right');
      });

      test('a nearer candidate on the other side of the held target does not win', () {
        final engine = GazeSnapEngine(resolver: resolver);
        _step(engine, const Offset(50, 50), 1000, [left, right]);
        for (var t = 1050; t <= 1500; t += 50) {
          expect(_step(engine, midLeft, t, [left, right]).target?.id, 'left');
        }
      });

      test('far apart targets: a clearly closer nearest candidate switches after two samples', () {
        final far = _t('far', const Rect.fromLTRB(150, 0, 250, 100));
        final engine = GazeSnapEngine(resolver: const GazeRectSnapResolver(maxRadius: 100));
        _step(engine, _inA, 1000, [a, far]);
        // At x = 140: a is 40 away (still within... best = far at 10), 10 + 16 < 40.
        expect(_step(engine, const Offset(140, 50), 1050, [a, far]).target?.id, 'a');
        expect(_step(engine, const Offset(140, 50), 1100, [a, far]).target?.id, 'far');
      });

      test('a higher priority candidate skips the margin', () {
        final key = _t('key', const Rect.fromLTRB(120, 0, 220, 100), priority: 1);
        final engine = GazeSnapEngine(resolver: resolver);
        _step(engine, const Offset(50, 50), 1000, [left, key]);
        expect(_step(engine, midRight, 1050, [left, key]).target?.id, 'left');
        // 2 < 18 but not by 16: only the missing margin lets it switch.
        expect(_step(engine, midRight, 1100, [left, key]).target?.id, 'key');
      });

      test('an equal priority candidate of a high tier still needs the margin', () {
        final l = _t('l', const Rect.fromLTRB(0, 0, 100, 100), priority: 1);
        final r = _t('r', const Rect.fromLTRB(120, 0, 220, 100), priority: 1);
        final engine = GazeSnapEngine(resolver: resolver);
        _step(engine, const Offset(50, 50), 1000, [l, r]);
        for (var t = 1050; t <= 1500; t += 50) {
          expect(_step(engine, midRight, t, [l, r]).target?.id, 'l');
        }
      });
    });
  });

  group('blink freeze', () {
    test('a gap above freezeGapMs does not advance the dwell', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      expect(_run(engine, _inA, [a], fromMs: 1050, toMs: 1400).progress, closeTo(0.4, 1e-9));
      // 300 ms of silence: frozen, progress does not jump.
      expect(_raw(engine, _inA, 1700, [a]).progress, closeTo(0.4, 1e-9));
      expect(_run(engine, _inA, [a], fromMs: 1750, toMs: 2000).progress, closeTo(0.7, 1e-9));
      _run(engine, _inA, [a], fromMs: 2050, toMs: 2250);
      expect(_raw(engine, _inA, 2300, [a]).fireReady?.id, 'a');
    });

    test('a gap of exactly freezeGapMs is not frozen', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      _run(engine, _inA, [a], fromMs: 1050, toMs: 1400);
      expect(_raw(engine, _inA, 1500, [a]).progress, closeTo(0.5, 1e-9));
    });

    test('several blinks accumulate', () {
      final engine = GazeSnapEngine();
      _raw(engine, _inA, 1000, [a]);
      _raw(engine, _inA, 1300, [a]);
      _raw(engine, _inA, 1600, [a]);
      // 600 ms frozen in total.
      expect(_raw(engine, _inA, 1700, [a]).progress, closeTo(0.1, 1e-9));
    });

    test('a switch drops the frozen time', () {
      final engine = GazeSnapEngine();
      _raw(engine, _inB, 1000, [a, b]);
      _raw(engine, _inB, 1400, [a, b]);
      _run(engine, _inA, [a, b], fromMs: 1450, toMs: 1550);
      expect(engine.target?.id, 'a');
      expect(_step(engine, _inA, 2050, [a, b]).progress, closeTo(0.5, 1e-9));
    });
  });

  group('gaze loss', () {
    test('a gap beyond gazeLossMs restarts the dwell', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      _run(engine, _inA, [a], fromMs: 1050, toMs: 1400);
      final u = _raw(engine, _inA, 1901, [a]);
      expect(u.progress, 0);
      expect(u.target?.id, 'a');
      expect(_step(engine, _inA, 2401, [a]).progress, closeTo(0.5, 1e-9));
    });

    test('a gap beyond gazeLossMs elsewhere exits', () {
      final engine = GazeSnapEngine();
      _raw(engine, _inA, 1000, [a]);
      final u = _raw(engine, const Offset(500, 500), 1700, [a]);
      expect(u.target, isNull);
      expect(u.targetChanged, isTrue);
    });

    test('gazeLost exits the target and keeps lastFire', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      _run(engine, _inA, [a], fromMs: 1050, toMs: 2000);
      engine.commitFire(2000);
      engine.gazeLost(2600);
      expect(engine.target, isNull);
      expect(engine.progress, 0);
      expect(engine.lastFire?.atMs, 2000);
    });

    test('after gazeLost the same spot stays held with repeat off', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      _run(engine, _inA, [a], fromMs: 1050, toMs: 2000);
      engine.commitFire(2000);
      engine.gazeLost(2600);
      final u = _run(engine, _inA, [a], fromMs: 3000, toMs: 6000);
      expect(u.target?.id, 'a');
      expect(u.progress, 0);
    });

    test('after gazeLost a new gap does not count as a blink', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      engine.gazeLost(1600);
      _step(engine, _inA, 3000, [a]);
      expect(_step(engine, _inA, 3500, [a]).progress, closeTo(0.5, 1e-9));
    });
  });

  group('held target refresh and migration', () {
    test('a held target follows its refreshed bounds and keeps the dwell', () {
      final engine = GazeSnapEngine();
      _run(engine, _inA, [a], fromMs: 1000, toMs: 1450);
      final moved = _t('a', _boundsA.shift(const Offset(8, 4)));
      final u = _step(engine, _inA, 1500, [moved]);
      expect(u.target?.bounds, moved.bounds);
      expect(u.pinned, moved.bounds.center);
      expect(u.progress, closeTo(0.5, 1e-9));
      expect(u.targetChanged, isFalse);
    });

    test('a target that jumped away from under the gaze under the same id restarts its dwell', () {
      final engine = GazeSnapEngine();
      _step(engine, const Offset(55, 50), 1000, [a]);
      _step(engine, const Offset(55, 50), 1500, [a]);
      // IoU 0.25, centers not mutually contained -> not the same spot; the gaze (55, 50) is no longer inside it (held by stickiness).
      final jumped = _t('a', const Rect.fromLTRB(60, 0, 160, 100));
      expect(_step(engine, const Offset(55, 50), 1550, [jumped]).progress, 0);
      expect(_step(engine, const Offset(55, 50), 2050, [jumped]).progress, closeTo(0.5, 1e-9));
    });

    test('a target that moved (scrolled) but still lies under the gaze keeps its dwell', () {
      final engine = GazeSnapEngine();
      _step(engine, const Offset(80, 50), 1000, [a]);
      _step(engine, const Offset(80, 50), 1500, [a]);
      final moved = _t('a', const Rect.fromLTRB(60, 0, 160, 100));
      expect(_step(engine, const Offset(80, 50), 1550, [moved]).progress, closeTo(0.55, 1e-9));
    });

    test('resetDwellOnMove false keeps the dwell like the overlay', () {
      final engine = GazeSnapEngine(config: const GazeSnapConfig(resetDwellOnMove: false));
      _step(engine, const Offset(80, 50), 1000, [a]);
      _step(engine, const Offset(80, 50), 1500, [a]);
      final jumped = _t('a', const Rect.fromLTRB(60, 0, 160, 100));
      expect(_step(engine, const Offset(80, 50), 1550, [jumped]).progress, closeTo(0.55, 1e-9));
    });

    test('a vanished id migrates to the same matchKey with IoU >= 0.5 and keeps the dwell', () {
      final engine = GazeSnapEngine();
      final old = _t('a#1', _boundsA, matchKey: 'ok');
      _run(engine, _inA, [old], fromMs: 1000, toMs: 1450);
      final next = _t('a#2', _boundsA.shift(const Offset(10, 0)), matchKey: 'ok');
      final u = _raw(engine, _inA, 1500, [next]);
      expect(u.target?.id, 'a#2');
      expect(u.progress, closeTo(0.5, 1e-9));
      expect(u.targetChanged, isTrue);
    });

    test('migration picks the best overlap among several candidates', () {
      final engine = GazeSnapEngine();
      _run(engine, _inA, [_t('a#1', _boundsA, matchKey: 'ok')], fromMs: 1000, toMs: 1450);
      final weak = _t('weak', _boundsA.shift(const Offset(30, 0)), matchKey: 'ok');
      final strong = _t('strong', _boundsA.shift(const Offset(5, 0)), matchKey: 'ok');
      expect(_raw(engine, _inA, 1500, [weak, strong]).target?.id, 'strong');
    });

    test('a different matchKey does not migrate', () {
      final engine = GazeSnapEngine();
      _run(engine, _inA, [_t('a#1', _boundsA, matchKey: 'ok')], fromMs: 1000, toMs: 1450);
      final u = _raw(engine, _inA, 1500, [_t('a#2', _boundsA, matchKey: 'other')]);
      expect(u.target?.id, 'a#2');
      expect(u.progress, 0, reason: 'the new target was entered fresh by the resolve pass');
    });

    test('without a matchKey on the held target nothing migrates', () {
      final engine = GazeSnapEngine();
      _run(engine, _inA, [_t('a#1', _boundsA)], fromMs: 1000, toMs: 1450);
      final u = _raw(engine, _inA, 1500, [_t('a#2', _boundsA)]);
      expect(u.target?.id, 'a#2');
      expect(u.progress, 0);
    });

    test('a matching key with too little overlap does not migrate', () {
      final engine = GazeSnapEngine();
      _run(engine, _inA, [_t('a#1', _boundsA, matchKey: 'ok')], fromMs: 1000, toMs: 1450);
      final u = _raw(engine, const Offset(80, 50), 1500, [_t('a#2', const Rect.fromLTRB(60, 0, 160, 100), matchKey: 'ok')]);
      expect(u.target?.id, 'a#2');
      expect(u.progress, 0);
    });

    test('a vanished target without a replacement exits', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      final u = _step(engine, _inA, 1100, [b]);
      expect(u.target, isNull);
      expect(u.pinned, _inA);
      expect(u.targetChanged, isTrue);
      final gone = _step(engine, _inA, 1150, const []);
      expect(gone.target, isNull);
    });

    test('a vanished target is replaced at once by a candidate that contains the gaze', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      final u = _step(engine, _inB, 1100, [b]);
      expect(u.target?.id, 'b');
      expect(u.targetChanged, isTrue);
      expect(u.progress, 0);
    });
  });

  group('re-arm after a fire', () {
    GazeSnapEngine fired() {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      _run(engine, _inA, [a], fromMs: 1050, toMs: 2000);
      engine.commitFire(2000);
      return engine;
    }

    test('repeat off: the fired spot stays held while the gaze stays', () {
      final engine = fired();
      final u = _run(engine, _inA, [a], fromMs: 2050, toMs: 10000);
      expect(u.target?.id, 'a');
      expect(u.progress, 0);
      expect(u.fireReady, isNull);
    });

    test('repeat off: after the gaze left the spot it fires again after a full dwell', () {
      final engine = fired();
      // Three samples beyond the exit radius clear the fire (and release the target).
      _run(engine, const Offset(300, 300), [a], fromMs: 2050, toMs: 2150);
      expect(engine.lastFire, isNull);
      expect(engine.target, isNull);
      _step(engine, _inA, 2200, [a]);
      expect(_step(engine, _inA, 2700, [a]).progress, closeTo(0.5, 1e-9));
      expect(_step(engine, _inA, 3200, [a]).fireReady?.id, 'a');
    });

    test('two samples outside do not clear the fire', () {
      final engine = fired();
      _run(engine, const Offset(300, 300), [a], fromMs: 2050, toMs: 2100);
      expect(engine.lastFire, isNotNull);
      _step(engine, _inA, 2150, [a]);
      _step(engine, const Offset(300, 300), 2200, [a]);
      _step(engine, const Offset(300, 300), 2250, [a]);
      expect(engine.lastFire, isNotNull, reason: 'the outside counter restarted at the inside sample');
      final u = _run(engine, _inA, [a], fromMs: 2300, toMs: 6000);
      expect(u.progress, 0);
    });

    test('repeat on: recovers for half the recovery time, then a full dwell', () {
      final engine = fired();
      // recoverMs 800 -> the dwell starts at 2000 + 400.
      expect(_step(engine, _inA, 2300, [a], repeat: true).progress, 0);
      expect(_step(engine, _inA, 2400, [a], repeat: true).progress, 0);
      expect(_step(engine, _inA, 2900, [a], repeat: true).progress, closeTo(0.5, 1e-9));
      expect(_step(engine, _inA, 3400, [a], repeat: true).fireReady?.id, 'a');
    });

    test('the recover factor comes from the config', () {
      final engine = GazeSnapEngine(config: const GazeSnapConfig(repeatRecoverFactor: 1));
      _step(engine, _inA, 1000, [a]);
      _run(engine, _inA, [a], fromMs: 1050, toMs: 2000);
      engine.commitFire(2000);
      expect(_step(engine, _inA, 2800, [a], repeat: true, recoverMs: 800).progress, 0);
      expect(_step(engine, _inA, 3300, [a], repeat: true, recoverMs: 800).progress, closeTo(0.5, 1e-9));
    });

    test('a different target is armed at once and clears the last fire', () {
      final engine = fired();
      _run(engine, _inB, [a, b], fromMs: 2050, toMs: 2150);
      expect(engine.target?.id, 'b');
      expect(engine.lastFire, isNull);
      expect(_step(engine, _inB, 2650, [a, b]).progress, closeTo(0.5, 1e-9));
    });

    test('N -> neighbour -> N works with repeat off', () {
      final engine = fired();
      _run(engine, _inB, [a, b], fromMs: 2050, toMs: 2150);
      _run(engine, _inA, [a, b], fromMs: 2200, toMs: 2300);
      expect(engine.target?.id, 'a');
      expect(_step(engine, _inA, 2800, [a, b]).progress, closeTo(0.5, 1e-9));
    });

    test('the same spot under a new id stays held (geometry decides)', () {
      final engine = fired();
      final renamed = _t('a-relabelled', _boundsA);
      final u = _run(engine, _inA, [renamed], fromMs: 2050, toMs: 5000);
      expect(u.target?.id, 'a-relabelled');
      expect(u.progress, 0);
    });

    test('an evicted element that re-enters at the same spot stays held', () {
      final engine = fired();
      engine.gazeLost(2600);
      final u = _run(engine, _inA, [a], fromMs: 2700, toMs: 5000);
      expect(u.progress, 0);
    });

    test('the same bounds in another group are another spot', () {
      final engine = GazeSnapEngine();
      final menu = _t('m', _boundsA, group: 'menu');
      _step(engine, _inA, 1000, [menu]);
      _run(engine, _inA, [menu], fromMs: 1050, toMs: 2000);
      engine.commitFire(2000);
      final node = _t('n', _boundsA, group: 'node');
      _step(engine, _inA, 2050, [node]);
      expect(_step(engine, _inA, 2550, [node]).progress, closeTo(0.5, 1e-9));
    });
  });

  group('reselectable targets', () {
    final key = _t('key', _boundsA, reselectable: true);

    test('the next dwell starts right at the commit, even with repeat off', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [key]);
      _run(engine, _inA, [key], fromMs: 1050, toMs: 2000);
      engine.commitFire(2000);
      expect(_step(engine, _inA, 2500, [key]).progress, closeTo(0.5, 1e-9));
      expect(_step(engine, _inA, 3000, [key]).fireReady?.id, 'key');
    });

    test('acceleration shortens each repeat down to minDwellMs', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [key], acceleration: 0.5);
      expect(_run(engine, _inA, [key], fromMs: 1050, toMs: 2000, acceleration: 0.5).fireReady?.id, 'key');
      engine.commitFire(2000); // next: max(400, 1000 * 0.5) = 500
      expect(_step(engine, _inA, 2250, [key], acceleration: 0.5).progress, closeTo(0.5, 1e-9));
      expect(_step(engine, _inA, 2500, [key], acceleration: 0.5).fireReady?.id, 'key');
      engine.commitFire(2500); // next: max(400, 500 * 0.5) = 400
      expect(_step(engine, _inA, 2700, [key], acceleration: 0.5).progress, closeTo(0.5, 1e-9));
      expect(_step(engine, _inA, 2900, [key], acceleration: 0.5).fireReady?.id, 'key');
      engine.commitFire(2900); // stays at the floor
      expect(_step(engine, _inA, 3300, [key], acceleration: 0.5).fireReady?.id, 'key');
    });

    test('minDwellMs comes from the config', () {
      final engine = GazeSnapEngine(config: const GazeSnapConfig(minDwellMs: 800));
      _step(engine, _inA, 1000, [key], acceleration: 0.1);
      _run(engine, _inA, [key], fromMs: 1050, toMs: 2000, acceleration: 0.1);
      engine.commitFire(2000);
      expect(_step(engine, _inA, 2400, [key], acceleration: 0.1).progress, closeTo(0.5, 1e-9));
    });

    test('acceleration 1 keeps the dwell', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [key]);
      _run(engine, _inA, [key], fromMs: 1050, toMs: 2000);
      engine.commitFire(2000);
      expect(_step(engine, _inA, 2999, [key]).fireReady, isNull);
      expect(_step(engine, _inA, 3000, [key]).fireReady?.id, 'key');
    });

    test('leaving the key resets the dwell to its own dwellMs', () {
      final other = _t('other', _boundsB, reselectable: true);
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [key, other], acceleration: 0.5);
      _run(engine, _inA, [key, other], fromMs: 1050, toMs: 2000, acceleration: 0.5);
      engine.commitFire(2000);
      // Hop to the neighbour and back.
      _run(engine, _inB, [key, other], fromMs: 2050, toMs: 2200, acceleration: 0.5);
      _run(engine, _inA, [key, other], fromMs: 2250, toMs: 2400, acceleration: 0.5);
      expect(engine.target?.id, 'key');
      // Entered again at 2350 (third contained sample) with the full 1000 ms.
      expect(_step(engine, _inA, 2850, [key, other], acceleration: 0.5).progress, closeTo(0.5, 1e-9));
    });

    test('a non-reselectable target is not accelerated', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a], acceleration: 0.5);
      _run(engine, _inA, [a], fromMs: 1050, toMs: 2000, acceleration: 0.5);
      engine.commitFire(2000);
      // Repeat on without recovery: the next dwell still takes the full 1000 ms.
      expect(_step(engine, _inA, 2500, [a], acceleration: 0.5, repeat: true, recoverMs: 0).progress, closeTo(0.5, 1e-9));
    });
  });

  group('reset', () {
    test('clears the target, the progress and lastFire', () {
      final engine = GazeSnapEngine();
      _step(engine, _inA, 1000, [a]);
      _run(engine, _inA, [a], fromMs: 1050, toMs: 2000);
      engine.commitFire(2000);
      engine.reset();
      expect(engine.target, isNull);
      expect(engine.progress, 0);
      expect(engine.lastFire, isNull);
      // A fresh session: the spot is not held any more and the first sample is no blink gap.
      _step(engine, _inA, 9000, [a]);
      expect(_step(engine, _inA, 9500, [a]).progress, closeTo(0.5, 1e-9));
    });
  });

  group('config', () {
    test('defaults match the overlay', () {
      const c = GazeSnapConfig();
      expect(c.exitRadius, 24);
      expect(c.containSwitchSamples, 3);
      expect(c.nearestSwitchSamples, 2);
      expect(c.nearestSwitchMargin, 16);
      expect(c.freezeGapMs, 100);
      expect(c.gazeLossMs, 500);
      expect(c.repeatRecoverFactor, 0.5);
      expect(c.fireClearSamples, 3);
      expect(c.minDwellMs, 400);
      expect(c.exitRadiusFor, isNull);
    });

    test('equality over all fields', () {
      expect(const GazeSnapConfig(), const GazeSnapConfig());
      expect(const GazeSnapConfig().hashCode, const GazeSnapConfig().hashCode);
      expect(const GazeSnapConfig(exitRadius: 30) == const GazeSnapConfig(), isFalse);
      expect(const GazeSnapConfig(minDwellMs: 100) == const GazeSnapConfig(), isFalse);
    });

    test('the resolver is pluggable', () {
      final engine = GazeSnapEngine(resolver: const GazeRectSnapResolver(maxRadius: 50));
      final u = _step(engine, const Offset(120, 50), 1000, [a]);
      expect(u.target?.id, 'a');
    });
  });

  group('GazeSnapTarget', () {
    test('equality includes the border radius', () {
      final r20 = BorderRadius.circular(20);
      expect(
        GazeSnapTarget(id: 'a', bounds: _boundsA, dwellMs: 500, borderRadius: r20),
        GazeSnapTarget(id: 'a', bounds: _boundsA, dwellMs: 500, borderRadius: r20),
      );
      expect(
        GazeSnapTarget(id: 'a', bounds: _boundsA, dwellMs: 500, borderRadius: r20).hashCode,
        GazeSnapTarget(id: 'a', bounds: _boundsA, dwellMs: 500, borderRadius: BorderRadius.circular(20)).hashCode,
      );
      expect(GazeSnapTarget(id: 'a', bounds: _boundsA, dwellMs: 500, borderRadius: r20) == GazeSnapTarget(id: 'a', bounds: _boundsA, dwellMs: 500), isFalse);
      expect(
        GazeSnapTarget(id: 'a', bounds: _boundsA, dwellMs: 500, borderRadius: r20) ==
            GazeSnapTarget(id: 'a', bounds: _boundsA, dwellMs: 500, borderRadius: BorderRadius.circular(8)),
        isFalse,
      );
      expect(const GazeSnapTarget(id: 'a', bounds: _boundsA, dwellMs: 500).borderRadius, isNull);
    });
  });
}
