//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/snap/gaze_snap_resolver.dart';
import 'package:gaze_interactive/src/snap/gaze_snap_target.dart';

GazeSnapTarget _t(String id, Rect bounds, {int priority = 0}) => GazeSnapTarget(id: id, bounds: bounds, dwellMs: 1000, priority: priority);

void main() {
  group('GazeSnapTarget', () {
    test('equality and hashCode cover all fields', () {
      const base = GazeSnapTarget(id: 'a', bounds: Rect.fromLTWH(0, 0, 10, 10), dwellMs: 500, group: 'g', priority: 1, reselectable: true, matchKey: 'k');
      const same = GazeSnapTarget(id: 'a', bounds: Rect.fromLTWH(0, 0, 10, 10), dwellMs: 500, group: 'g', priority: 1, reselectable: true, matchKey: 'k');
      expect(base, same);
      expect(base.hashCode, same.hashCode);
      expect(
        base == const GazeSnapTarget(id: 'b', bounds: Rect.fromLTWH(0, 0, 10, 10), dwellMs: 500, group: 'g', priority: 1, reselectable: true, matchKey: 'k'),
        isFalse,
      );
      expect(
        base == const GazeSnapTarget(id: 'a', bounds: Rect.fromLTWH(0, 0, 11, 10), dwellMs: 500, group: 'g', priority: 1, reselectable: true, matchKey: 'k'),
        isFalse,
      );
      expect(
        base == const GazeSnapTarget(id: 'a', bounds: Rect.fromLTWH(0, 0, 10, 10), dwellMs: 501, group: 'g', priority: 1, reselectable: true, matchKey: 'k'),
        isFalse,
      );
      expect(
        base == const GazeSnapTarget(id: 'a', bounds: Rect.fromLTWH(0, 0, 10, 10), dwellMs: 500, group: 'h', priority: 1, reselectable: true, matchKey: 'k'),
        isFalse,
      );
      expect(
        base == const GazeSnapTarget(id: 'a', bounds: Rect.fromLTWH(0, 0, 10, 10), dwellMs: 500, group: 'g', priority: 2, reselectable: true, matchKey: 'k'),
        isFalse,
      );
      expect(base == const GazeSnapTarget(id: 'a', bounds: Rect.fromLTWH(0, 0, 10, 10), dwellMs: 500, group: 'g', priority: 1, matchKey: 'k'), isFalse);
      expect(base == const GazeSnapTarget(id: 'a', bounds: Rect.fromLTWH(0, 0, 10, 10), dwellMs: 500, group: 'g', priority: 1, reselectable: true), isFalse);
    });
  });

  group('GazeRectSnapResolver', () {
    test('no targets resolve to nothing', () {
      expect(const GazeRectSnapResolver().resolve(Offset.zero, const []), isNull);
    });

    test('containment: the smallest containing target wins', () {
      final big = _t('big', const Rect.fromLTWH(0, 0, 400, 400));
      final small = _t('small', const Rect.fromLTWH(90, 90, 40, 40));
      final result = const GazeRectSnapResolver().resolve(const Offset(100, 100), [big, small]);
      expect(result?.target.id, 'small');
      expect(result?.distance, 0);
      expect(result?.isContained, isTrue);
    });

    test('containment tie: the first target wins', () {
      final a = _t('a', const Rect.fromLTWH(0, 0, 100, 100));
      final b = _t('b', const Rect.fromLTWH(0, 0, 100, 100));
      expect(const GazeRectSnapResolver().resolve(const Offset(50, 50), [a, b])?.target.id, 'a');
      expect(const GazeRectSnapResolver().resolve(const Offset(50, 50), [b, a])?.target.id, 'b');
    });

    test('the edge counts as contained', () {
      final a = _t('a', const Rect.fromLTRB(0, 0, 100, 100));
      expect(const GazeRectSnapResolver().resolve(const Offset(100, 100), [a])?.isContained, isTrue);
    });

    test('maxRadius 0 is containment only', () {
      final a = _t('a', const Rect.fromLTRB(0, 0, 100, 100));
      expect(const GazeRectSnapResolver().resolve(const Offset(101, 50), [a]), isNull);
    });

    test('nearest by edge distance within maxRadius', () {
      final a = _t('a', const Rect.fromLTRB(0, 0, 100, 100));
      final b = _t('b', const Rect.fromLTRB(150, 0, 250, 100));
      final result = const GazeRectSnapResolver(maxRadius: 60).resolve(const Offset(130, 50), [a, b]);
      expect(result?.target.id, 'b');
      expect(result?.distance, 20);
      expect(result?.isContained, isFalse);
    });

    test('maxRadius is exclusive and far targets are ignored', () {
      final a = _t('a', const Rect.fromLTRB(0, 0, 100, 100));
      expect(const GazeRectSnapResolver(maxRadius: 30).resolve(const Offset(130, 50), [a]), isNull);
      expect(const GazeRectSnapResolver(maxRadius: 31).resolve(const Offset(130, 50), [a])?.distance, 30);
    });

    test('containment beats a nearer-looking target of the same tier', () {
      final contained = _t('c', const Rect.fromLTRB(0, 0, 100, 100));
      final near = _t('n', const Rect.fromLTRB(101, 0, 200, 100));
      expect(const GazeRectSnapResolver(maxRadius: 50).resolve(const Offset(100, 50), [near, contained])?.target.id, 'c');
    });

    test('overlay-first: a high tier candidate wins over a containing node', () {
      final node = _t('node', const Rect.fromLTRB(0, 0, 200, 200));
      final key = _t('key', const Rect.fromLTRB(10, 10, 60, 60), priority: 1);
      // Gaze is inside both: the higher tier is resolved first.
      expect(const GazeRectSnapResolver().resolve(const Offset(30, 30), [node, key])?.target.id, 'key');
      // Gaze is only inside the node: the high tier yields nothing, the lower tier is used.
      expect(const GazeRectSnapResolver().resolve(const Offset(150, 150), [node, key])?.target.id, 'node');
    });

    test('a nearest candidate of a higher tier beats a containing lower tier target', () {
      final node = _t('node', const Rect.fromLTRB(0, 0, 200, 200));
      final key = _t('key', const Rect.fromLTRB(205, 0, 260, 50), priority: 2);
      final result = const GazeRectSnapResolver(maxRadius: 10).resolve(const Offset(198, 25), [node, key]);
      expect(result?.target.id, 'key');
      expect(result?.distance, 7);
    });

    test('tiers are tried from the highest to the lowest', () {
      final low = _t('low', const Rect.fromLTRB(0, 0, 100, 100));
      final mid = _t('mid', const Rect.fromLTRB(0, 0, 100, 100), priority: 1);
      final high = _t('high', const Rect.fromLTRB(0, 0, 100, 100), priority: 5);
      expect(const GazeRectSnapResolver().resolve(const Offset(50, 50), [low, mid, high])?.target.id, 'high');
      expect(const GazeRectSnapResolver().resolve(const Offset(50, 50), [low, mid])?.target.id, 'mid');
    });
  });
}
