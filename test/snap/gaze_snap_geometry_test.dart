//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/snap/gaze_snap_geometry.dart';

void main() {
  group('distanceToRectEdge', () {
    const r = Rect.fromLTRB(100, 100, 200, 200);

    test('is zero inside and on the edge', () {
      expect(distanceToRectEdge(const Offset(150, 150), r), 0);
      expect(distanceToRectEdge(const Offset(100, 100), r), 0);
      expect(distanceToRectEdge(const Offset(200, 200), r), 0);
      expect(distanceToRectEdge(const Offset(100, 175), r), 0);
    });

    test('measures straight out from the nearest edge', () {
      expect(distanceToRectEdge(const Offset(90, 150), r), 10);
      expect(distanceToRectEdge(const Offset(210, 150), r), 10);
      expect(distanceToRectEdge(const Offset(150, 96), r), 4);
      expect(distanceToRectEdge(const Offset(150, 225), r), 25);
    });

    test('measures diagonally from a corner', () {
      // 3-4-5 triangle off the top-left corner.
      expect(distanceToRectEdge(const Offset(96, 97), r), closeTo(5, 1e-9));
      expect(distanceToRectEdge(const Offset(203, 204), r), closeTo(5, 1e-9));
    });
  });

  group('rectIntersectionOverUnion', () {
    const a = Rect.fromLTWH(0, 0, 100, 100);

    test('identical rects are 1', () {
      expect(rectIntersectionOverUnion(a, a), 1);
    });

    test('disjoint and merely touching rects are 0', () {
      expect(rectIntersectionOverUnion(a, const Rect.fromLTWH(200, 0, 100, 100)), 0);
      expect(rectIntersectionOverUnion(a, const Rect.fromLTWH(100, 0, 100, 100)), 0);
    });

    test('half overlap', () {
      // 50x100 intersection, union = 10000 + 10000 - 5000.
      expect(rectIntersectionOverUnion(a, const Rect.fromLTWH(50, 0, 100, 100)), closeTo(5000 / 15000, 1e-9));
    });

    test('a contained rect is the ratio of the areas', () {
      expect(rectIntersectionOverUnion(a, const Rect.fromLTWH(0, 0, 50, 100)), closeTo(0.5, 1e-9));
    });

    test('degenerate rects are 0', () {
      expect(rectIntersectionOverUnion(Rect.zero, Rect.zero), 0);
    });
  });
}
