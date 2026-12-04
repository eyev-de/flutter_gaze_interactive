//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/snap/gaze_snap_engine.dart';
import 'package:gaze_interactive/src/snap/gaze_snap_rearm.dart';

/// Port of skyle test/snap_rearm_test.dart: the overlay's WindowType is the generic group here.
void main() {
  const key = Rect.fromLTWH(100, 400, 60, 80);
  const recoverMs = 800;
  const GazeSnapFire fired = (id: 'k', bounds: key, group: null, atMs: 10000);

  group('snapDwellStartMs', () {
    test('no last fire starts at entry', () {
      expect(snapDwellStartMs(enteredAtMs: 500, last: null, sameSpot: false, repeat: true, recoverMs: recoverMs), 500);
      expect(snapDwellStartMs(enteredAtMs: 500, last: null, sameSpot: true, repeat: false, recoverMs: recoverMs), 500);
    });

    test('a different spot starts at entry whatever repeat says', () {
      expect(snapDwellStartMs(enteredAtMs: 10100, last: fired, sameSpot: false, repeat: false, recoverMs: recoverMs), 10100);
      expect(snapDwellStartMs(enteredAtMs: 10100, last: fired, sameSpot: false, repeat: true, recoverMs: recoverMs), 10100);
    });

    test('same spot with repeat off is held', () {
      expect(snapDwellStartMs(enteredAtMs: 10100, last: fired, sameSpot: true, repeat: false, recoverMs: recoverMs), isNull);
    });

    test('same spot with repeat on starts after half the recovery time', () {
      expect(snapDwellStartMs(enteredAtMs: 10000, last: fired, sameSpot: true, repeat: true, recoverMs: recoverMs), 10400);
      // Entered long after the recovery: never before entry.
      expect(snapDwellStartMs(enteredAtMs: 20000, last: fired, sameSpot: true, repeat: true, recoverMs: recoverMs), 20000);
    });

    test('the recover factor is a parameter', () {
      expect(snapDwellStartMs(enteredAtMs: 10000, last: fired, sameSpot: true, repeat: true, recoverMs: recoverMs, repeatRecoverFactor: 1), 10800);
    });
  });

  group('isSameSnapSpot', () {
    test('identical bounds', () {
      expect(isSameSnapSpot(bounds: key, group: null, last: fired), isTrue);
    });

    test('re-resolved target with new id but the same bounds right after the fire waits for the recovery time', () {
      // The helper takes no id: only the geometry decides.
      const reEntered = Rect.fromLTWH(100, 400, 60, 80);
      final same = isSameSnapSpot(bounds: reEntered, group: null, last: fired);
      expect(same, isTrue);
      final start = snapDwellStartMs(enteredAtMs: 10050, last: fired, sameSpot: same, repeat: true, recoverMs: recoverMs);
      expect(start, greaterThanOrEqualTo(fired.atMs + (recoverMs * 0.5).round()));
      expect(snapDwellStartMs(enteredAtMs: 10050, last: fired, sameSpot: same, repeat: false, recoverMs: recoverMs), isNull);
    });

    test('slightly shifted bounds (IoU >= 0.5) are the same spot', () {
      expect(isSameSnapSpot(bounds: key.shift(const Offset(8, 4)), group: null, last: fired), isTrue);
      expect(isSameSnapSpot(bounds: key.inflate(6), group: null, last: fired), isTrue);
    });

    test('a much larger rect around the same center is the same spot', () {
      expect(isSameSnapSpot(bounds: key.inflate(40), group: null, last: fired), isTrue);
    });

    test('a neighbouring key (adjacent rect) is not the same spot', () {
      expect(isSameSnapSpot(bounds: key.shift(Offset(key.width + 4, 0)), group: null, last: fired), isFalse);
      expect(isSameSnapSpot(bounds: key.shift(Offset(0, key.height + 4)), group: null, last: fired), isFalse);
    });

    test('a different group is not the same spot', () {
      expect(isSameSnapSpot(bounds: key, group: 'keyboard', last: fired), isFalse);
      const GazeSnapFire menuFire = (id: 'm', bounds: key, group: 'menu', atMs: 1);
      expect(isSameSnapSpot(bounds: key, group: 'keyboard', last: menuFire), isFalse);
      expect(isSameSnapSpot(bounds: key, group: 'menu', last: menuFire), isTrue);
    });
  });

  group('gazeLeftSnapFire', () {
    const exitRadius = 24.0;

    test('inside the bounds is not left', () {
      expect(gazeLeftSnapFire(gaze: key.center, last: fired, exitRadius: exitRadius), isFalse);
    });

    test('within the exit radius of the bounds is not left', () {
      expect(gazeLeftSnapFire(gaze: Offset(key.right + 20, key.center.dy), last: fired, exitRadius: exitRadius), isFalse);
      expect(gazeLeftSnapFire(gaze: Offset(key.right + exitRadius, key.center.dy), last: fired, exitRadius: exitRadius), isFalse);
    });

    test('beyond the exit radius is left', () {
      expect(gazeLeftSnapFire(gaze: Offset(key.right + 30, key.center.dy), last: fired, exitRadius: exitRadius), isTrue);
      expect(gazeLeftSnapFire(gaze: Offset(key.left - 10, key.top - 30), last: fired, exitRadius: exitRadius), isTrue);
    });

    test('needs three consecutive samples to clear', () {
      expect(const GazeSnapConfig().fireClearSamples, 3);
    });
  });
}
