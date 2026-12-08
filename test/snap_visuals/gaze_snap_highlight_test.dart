//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/core/gaze_pointer_style.dart';
import 'package:gaze_interactive/src/widgets/snap/gaze_pointer_ring.dart';
import 'package:gaze_interactive/src/widgets/snap/gaze_snap_highlight.dart';
import 'package:gaze_interactive/src/widgets/snap/gaze_snap_highlight_box.dart';

const _style = GazePointerStyle(size: 50);
const _gaze = Offset(100, 120);
const _target = Rect.fromLTWH(200, 150, 80, 40);

Widget _host({
  GazePointerStyle style = _style,
  Rect? target,
  Offset gaze = _gaze,
  double progress = 0,
  int fireTick = 0,
  bool showRingWhenFree = true,
  BorderRadius? radius,
}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 400,
        height: 300,
        child: Stack(
          children: [
            Positioned.fill(
              child: GazeSnapHighlight(
                style: style,
                targetRect: target,
                rawGaze: gaze,
                progress: progress,
                fireTick: fireTick,
                showRingWhenFree: showRingWhenFree,
                targetBorderRadius: radius,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('free: draws the ring at the gaze and no box', (tester) async {
    await tester.pumpWidget(_host());
    expect(find.byType(GazePointerRing), findsOneWidget);
    expect(find.byType(GazeSnapHighlightBox), findsNothing);
    expect(tester.getCenter(find.byType(GazePointerRing)), _gaze);
    expect(tester.getSize(find.byType(GazePointerRing)), const Size.square(50));
  });

  testWidgets('free: the ring follows the gaze', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pumpWidget(_host(gaze: const Offset(300, 40)));
    expect(tester.getCenter(find.byType(GazePointerRing)), const Offset(300, 40));
  });

  testWidgets('free: no ring when showRingWhenFree is off', (tester) async {
    await tester.pumpWidget(_host(showRingWhenFree: false));
    expect(find.byType(GazePointerRing), findsNothing);
    expect(find.byType(GazeSnapHighlightBox), findsNothing);
  });

  testWidgets('snapped: after the morph a box sits on the target with the resting outset', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pumpWidget(_host(target: _target));
    // The morph runs from the ring: it is never drawn as a second ring next to the box.
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.byType(GazeSnapHighlightBox), findsOneWidget);
    expect(find.byType(GazePointerRing), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(GazeSnapHighlightBox), findsOneWidget);
    expect(find.byType(GazePointerRing), findsNothing);
    expect(tester.getRect(find.byType(GazeSnapHighlightBox)), _target.inflate(14));
  });

  testWidgets('snapped: the box contracts onto the element with the dwell progress', (tester) async {
    await tester.pumpWidget(_host(target: _target));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(GazeSnapHighlightBox)), _target.inflate(14));
    await tester.pumpWidget(_host(target: _target, progress: 1));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(GazeSnapHighlightBox)), _target.inflate(2));
    final box = tester.widget<GazeSnapHighlightBox>(find.byType(GazeSnapHighlightBox));
    expect(box.contraction, closeTo(1, 1e-9));
    expect(box.morph, 1);
  });

  testWidgets('snapped: switching targets hops the box', (tester) async {
    const next = Rect.fromLTWH(20, 200, 60, 60);
    await tester.pumpWidget(_host(target: _target));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_host(target: next));
    await tester.pump(const Duration(milliseconds: 40));
    final mid = tester.getRect(find.byType(GazeSnapHighlightBox));
    expect(mid, isNot(_target.inflate(14)));
    expect(mid, isNot(next.inflate(14)));
    expect(find.byType(GazePointerRing), findsNothing);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(GazeSnapHighlightBox)), next.inflate(14));
  });

  testWidgets('fireTick change plays the pulse and returns to rest', (tester) async {
    await tester.pumpWidget(_host(target: _target, progress: 1));
    await tester.pumpAndSettle();
    expect(tester.widget<GazeSnapHighlightBox>(find.byType(GazeSnapHighlightBox)).flash, 0);
    await tester.pumpWidget(_host(target: _target, progress: 1, fireTick: 1));
    await tester.pump(const Duration(milliseconds: 170));
    expect(tester.widget<GazeSnapHighlightBox>(find.byType(GazeSnapHighlightBox)).flash, greaterThan(0.9));
    await tester.pumpAndSettle();
    expect(tester.widget<GazeSnapHighlightBox>(find.byType(GazeSnapHighlightBox)).flash, closeTo(0, 1e-9));
    expect(tester.takeException(), isNull);
  });

  testWidgets('released: the box morphs back into the ring at the gaze', (tester) async {
    await tester.pumpWidget(_host(target: _target));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_host());
    await tester.pump(const Duration(milliseconds: 40));
    // Mid-morph: still the box widget (turning into the ring), no separate ring on top.
    expect(find.byType(GazeSnapHighlightBox), findsOneWidget);
    expect(find.byType(GazePointerRing), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(GazeSnapHighlightBox), findsNothing);
    expect(find.byType(GazePointerRing), findsOneWidget);
    expect(tester.getCenter(find.byType(GazePointerRing)), _gaze);
  });

  testWidgets('released with showRingWhenFree off: nothing remains', (tester) async {
    await tester.pumpWidget(_host(target: _target, showRingWhenFree: false));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_host(showRingWhenFree: false));
    await tester.pumpAndSettle();
    expect(find.byType(GazeSnapHighlightBox), findsNothing);
    expect(find.byType(GazePointerRing), findsNothing);
  });

  testWidgets('mounted while snapped: the box is there right away', (tester) async {
    await tester.pumpWidget(_host(target: _target));
    expect(find.byType(GazeSnapHighlightBox), findsOneWidget);
    expect(find.byType(GazePointerRing), findsNothing);
  });

  testWidgets('re-snapping while the box still closes turns around without a jump to the ring', (tester) async {
    await tester.pumpWidget(_host(target: _target));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_host());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(_host(target: _target));
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.byType(GazeSnapHighlightBox), findsOneWidget);
    expect(find.byType(GazePointerRing), findsNothing);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(GazeSnapHighlightBox)), _target.inflate(14));
  });

  group('center dot', () {
    const dotStyle = GazePointerStyle(size: 50, centerDot: true);

    testWidgets('free: the dot sits in the ring', (tester) async {
      await tester.pumpWidget(_host(style: dotStyle));
      final dot = find.byType(GazePointerCenterDot);
      expect(dot, findsOneWidget);
      expect(tester.getCenter(dot), _gaze);
      expect(tester.getSize(dot), Size.square(dotStyle.centerDotDiameter));
    });

    testWidgets('snapped: the dot stays on the real gaze inside the box', (tester) async {
      const gazeInside = Offset(230, 170);
      await tester.pumpWidget(_host(style: dotStyle, target: _target, gaze: gazeInside));
      await tester.pumpAndSettle();
      final dot = find.byType(GazePointerCenterDot);
      expect(dot, findsOneWidget);
      expect(tester.getCenter(dot), gazeInside);
    });

    testWidgets('snapped: a gaze outside the box is clamped into it', (tester) async {
      await tester.pumpWidget(_host(style: dotStyle, target: _target));
      await tester.pumpAndSettle();
      final dot = tester.getCenter(find.byType(GazePointerCenterDot));
      expect(_target.inflate(14).contains(dot), isTrue);
      expect(dot.dx, closeTo(_target.inflate(14).left + dotStyle.centerDotDiameter / 2, 1e-6));
    });

    testWidgets('without centerDot there is no dot', (tester) async {
      await tester.pumpWidget(_host(target: _target));
      await tester.pumpAndSettle();
      expect(find.byType(GazePointerCenterDot), findsNothing);
    });
  });

  group('element shape', () {
    BorderRadius boxRadius(WidgetTester tester) {
      final deco =
          tester.widget<DecoratedBox>(find.descendant(of: find.byType(GazeSnapHighlightBox), matching: find.byType(DecoratedBox))).decoration as BoxDecoration;
      return deco.borderRadius! as BorderRadius;
    }

    testWidgets('null radius keeps the old look: 12 at rest, 8 when the dwell landed', (tester) async {
      await tester.pumpWidget(_host(target: _target));
      await tester.pumpAndSettle();
      expect(boxRadius(tester), BorderRadius.circular(12));
      await tester.pumpWidget(_host(target: _target, progress: 1));
      await tester.pumpAndSettle();
      expect(boxRadius(tester), BorderRadius.circular(8));
    });

    testWidgets('a radius makes the box concentric: element radius plus the current outset', (tester) async {
      await tester.pumpWidget(_host(target: _target, radius: BorderRadius.circular(10)));
      await tester.pumpAndSettle();
      expect(boxRadius(tester), BorderRadius.circular(24), reason: '10 + resting outset 14');
      await tester.pumpWidget(_host(target: _target, radius: BorderRadius.circular(10), progress: 1));
      await tester.pumpAndSettle();
      expect(boxRadius(tester), BorderRadius.circular(12), reason: '10 + landed outset 2');
    });

    testWidgets('a circular element (huge radius) gets a circular box, a pill a stadium', (tester) async {
      const circle = Rect.fromLTWH(200, 100, 40, 40);
      await tester.pumpWidget(_host(target: circle, radius: BorderRadius.circular(999)));
      await tester.pumpAndSettle();
      // Clamped to the element's half side (20) plus the outset 14 = half of the 68 box.
      expect(boxRadius(tester), BorderRadius.circular(34));
      expect(tester.getSize(find.byType(GazeSnapHighlightBox)), const Size.square(68));
      await tester.pumpWidget(_host(target: _target, radius: BorderRadius.circular(999)));
      await tester.pumpAndSettle();
      expect(boxRadius(tester), BorderRadius.circular(34), reason: 'half of the shortest side (40 / 2) + 14');
    });

    testWidgets('per-corner radii are kept corner by corner', (tester) async {
      const radius = BorderRadius.only(topLeft: Radius.circular(4), bottomRight: Radius.circular(16));
      await tester.pumpWidget(_host(target: _target, radius: radius));
      await tester.pumpAndSettle();
      expect(
        boxRadius(tester),
        const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(14), bottomLeft: Radius.circular(14), bottomRight: Radius.circular(30)),
      );
    });

    testWidgets('the ring morphs smoothly into the target radius', (tester) async {
      await tester.pumpWidget(_host());
      await tester.pumpWidget(_host(target: _target, radius: BorderRadius.circular(10)));
      await tester.pump(const Duration(milliseconds: 40));
      final mid = boxRadius(tester).topLeft.x;
      expect(mid, greaterThan(24));
      final rect = tester.getRect(find.byType(GazeSnapHighlightBox));
      expect(mid, lessThanOrEqualTo(rect.shortestSide / 2 + 1e-6));
      await tester.pumpAndSettle();
      expect(boxRadius(tester), BorderRadius.circular(24));
    });

    testWidgets('a hop interpolates the radius together with the rect', (tester) async {
      const next = Rect.fromLTWH(20, 200, 60, 60);
      await tester.pumpWidget(_host(target: _target, radius: BorderRadius.circular(4)));
      await tester.pumpAndSettle();
      expect(boxRadius(tester), BorderRadius.circular(18));
      await tester.pumpWidget(_host(target: next, radius: BorderRadius.circular(20)));
      await tester.pump(const Duration(milliseconds: 40));
      final mid = boxRadius(tester).topLeft.x;
      expect(mid, greaterThan(18));
      expect(mid, lessThan(34));
      await tester.pumpAndSettle();
      expect(boxRadius(tester), BorderRadius.circular(34));
    });

    testWidgets('GazeSnapHighlightBox: radius follows the standalone size minus the outset', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 68,
              height: 68,
              child: GazeSnapHighlightBox(style: _style, contraction: 0, flash: 0, borderRadius: BorderRadius.all(Radius.circular(100)), outset: 14),
            ),
          ),
        ),
      );
      final deco = tester.widget<DecoratedBox>(find.byType(DecoratedBox)).decoration as BoxDecoration;
      expect(deco.borderRadius, BorderRadius.circular(34));
    });
  });
}
