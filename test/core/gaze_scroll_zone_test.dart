//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/core/gaze_scroll_zone.dart';

void main() {
  const bounds = Rect.fromLTRB(100, 200, 300, 600);

  group('GazeScrollZone geometry', () {
    test('vertical start and end strips span the full width', () {
      final start = GazeScrollZone.start(bounds, Axis.vertical, 0.25);
      final end = GazeScrollZone.end(bounds, Axis.vertical, 0.25);
      expect(start.rect, const Rect.fromLTRB(100, 200, 300, 300));
      expect(end.rect, const Rect.fromLTRB(100, 500, 300, 600));
      expect(start.atStart, isTrue);
      expect(end.atStart, isFalse);
    });

    test('horizontal start and end strips span the full height', () {
      final start = GazeScrollZone.start(bounds, Axis.horizontal, 0.25);
      final end = GazeScrollZone.end(bounds, Axis.horizontal, 0.25);
      expect(start.rect, const Rect.fromLTRB(100, 200, 150, 600));
      expect(end.rect, const Rect.fromLTRB(250, 200, 300, 600));
    });

    test('overlaps is true only for a gaze rect touching the strip', () {
      final top = GazeScrollZone.start(bounds, Axis.vertical, 0.25);
      expect(top.overlaps(Rect.fromCenter(center: const Offset(200, 250), width: 3, height: 3)), isTrue);
      expect(top.overlaps(Rect.fromCenter(center: const Offset(200, 400), width: 3, height: 3)), isFalse);
    });
  });

  group('GazeScrollZone speed', () {
    test('vertical start: 0 at the inner edge, max at the outer edge', () {
      final top = GazeScrollZone.start(bounds, Axis.vertical, 0.25);
      expect(top.speed(const Rect.fromLTRB(190, 300, 210, 310), 10), 0);
      expect(top.speed(const Rect.fromLTRB(190, 250, 210, 260), 10), 5);
      expect(top.speed(const Rect.fromLTRB(190, 200, 210, 210), 10), 10);
    });

    test('vertical end: 0 at the inner edge, max at the outer edge', () {
      final bottom = GazeScrollZone.end(bounds, Axis.vertical, 0.25);
      expect(bottom.speed(const Rect.fromLTRB(190, 490, 210, 500), 10), 0);
      expect(bottom.speed(const Rect.fromLTRB(190, 540, 210, 550), 10), 5);
      expect(bottom.speed(const Rect.fromLTRB(190, 590, 210, 600), 10), 10);
    });

    test('horizontal start and end use the outer gaze edge by default', () {
      final left = GazeScrollZone.start(bounds, Axis.horizontal, 0.25);
      final right = GazeScrollZone.end(bounds, Axis.horizontal, 0.25);
      // left strip x 100..150: the gaze left edge is measured
      expect(left.speed(const Rect.fromLTRB(125, 300, 145, 310), 8), 4);
      // right strip x 250..300: the gaze right edge is measured
      expect(right.speed(const Rect.fromLTRB(255, 300, 275, 310), 8), 4);
    });

    test('outerEdge false measures the gaze edge nearest the inner edge of the strip', () {
      final left = GazeScrollZone.start(bounds, Axis.horizontal, 0.25);
      final right = GazeScrollZone.end(bounds, Axis.horizontal, 0.25);
      const leftGaze = Rect.fromLTRB(110, 300, 130, 310);
      const rightGaze = Rect.fromLTRB(270, 300, 290, 310);
      expect(left.speed(leftGaze, 10, outerEdge: false), 4);
      expect(left.speed(leftGaze, 10), 8);
      expect(right.speed(rightGaze, 10, outerEdge: false), 4);
      expect(right.speed(rightGaze, 10), 8);
    });

    test('speed scales linearly with the maximum speed', () {
      final top = GazeScrollZone.start(bounds, Axis.vertical, 0.5);
      const gaze = Rect.fromLTRB(190, 250, 210, 260);
      expect(top.speed(gaze, 4), 2 * top.speed(gaze, 2));
    });
  });
}
