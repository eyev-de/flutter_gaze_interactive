//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/widgets/pointer/view/pointer_circle.dart';
import 'package:gaze_interactive/src/widgets/snap/gaze_snap_highlight_box.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _route = 'a';
const _a = Rect.fromLTWH(50, 50, 200, 100);
const _b = Rect.fromLTWH(400, 50, 200, 100);

class _Harness {
  _Harness(this.tester, this.state);
  final WidgetTester tester;
  final GazeInteractiveState state;
  int nowMs = 1000;

  /// Streams [gaze] for [ms] milliseconds in 20 ms steps (one sample per step, so the cursor idle timer never runs out).
  Future<void> look(Offset gaze, int ms) async {
    for (var elapsed = 0; elapsed < ms; elapsed += 20) {
      nowMs += 20;
      state.onGaze(gaze);
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  /// Lets the cursor idle timer and animations run out.
  Future<void> settle() => tester.pump(const Duration(seconds: 2));
}

Widget _button({
  required Rect rect,
  required VoidCallback onTap,
  String route = _route,
  int? dwellMs,
  bool gazeInteractive = true,
  bool reselectable = false,
  GazeDwellGroup group = GazeDwellGroup.standard,
  String label = '',
  BorderRadius? borderRadius,
}) {
  return Positioned.fromRect(
    rect: rect,
    child: GazeButton(
      onTap: onTap,
      properties: GazeButtonProperties(
        route: route,
        text: Text(label),
        animationDuration: dwellMs,
        dwellGroup: group,
        gazeInteractive: gazeInteractive,
        reselectable: reselectable,
        innerPadding: EdgeInsets.zero,
        borderRadius: borderRadius ?? const BorderRadius.all(Radius.circular(20)),
      ),
    ),
  );
}

Future<_Harness> _mount(WidgetTester tester, List<Widget> children, {Map<String, Object> prefs = const {}, bool pointerView = true, Widget? extra}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(await SharedPreferences.getInstance()));
  final harness = _Harness(tester, state);
  state.diagnosticNowMs = () => harness.nowMs;
  await tester.pumpWidget(
    GazeContext(
      state: state,
      child: MaterialApp(
        home: Scaffold(
          body: Stack(fit: StackFit.expand, children: [...children, if (extra != null) extra, if (pointerView) GazePointerView()]),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
  state.currentRoute = _route;
  await tester.pump(const Duration(milliseconds: 1));
  // Resolve the lazily created settings once, so their zero-duration timers are flushed.
  state.ref.read(state.recoverTime);
  state.ref.read(state.reselectionAcceleration);
  await tester.pump(const Duration(milliseconds: 1));
  return harness;
}

void main() {
  group('dwell activation', () {
    testWidgets('a button is activated once after its dwell while the gaze rests on it', (tester) async {
      var taps = 0;
      final h = await _mount(tester, [_button(rect: _a, onTap: () => taps++, dwellMs: 600)]);
      await h.look(_a.center, 400);
      expect(taps, 0, reason: 'the dwell has not completed yet');
      await h.look(_a.center, 400);
      expect(taps, 1);
      // Holding the gaze does not repeat a non-reselectable button.
      await h.look(_a.center, 2000);
      expect(taps, 1);
      await h.settle();
    });

    testWidgets('the gaze leaving before the dwell completed activates nothing, the other button fires on its own dwell', (tester) async {
      var a = 0;
      var b = 0;
      final h = await _mount(tester, [_button(rect: _a, onTap: () => a++, dwellMs: 600), _button(rect: _b, onTap: () => b++, dwellMs: 600)]);
      await h.look(_a.center, 400);
      await h.look(_b.center, 400);
      expect(a, 0);
      expect(b, 0, reason: 'the dwell restarted on the other button');
      await h.look(_b.center, 400);
      expect(a, 0);
      expect(b, 1);
      await h.settle();
    });

    testWidgets('nothing happens on a different route', (tester) async {
      var taps = 0;
      final h = await _mount(tester, [_button(rect: _a, onTap: () => taps++, dwellMs: 200, route: 'other')]);
      await h.look(_a.center, 1500);
      expect(taps, 0);
      expect(h.state.snap.view.value.targetRect, isNull);
      await h.settle();
    });

    testWidgets('a route change drops the held snap target', (tester) async {
      var taps = 0;
      final h = await _mount(tester, [_button(rect: _a, onTap: () => taps++, dwellMs: 1000)]);
      await h.look(_a.center, 400);
      expect(h.state.snap.view.value.targetRect, isNotNull);
      h.state.currentRoute = 'other';
      await tester.pump(const Duration(milliseconds: 1));
      await h.look(_a.center, 1500);
      expect(taps, 0);
      expect(h.state.snap.view.value.targetRect, isNull);
      await h.settle();
    });

    testWidgets('nothing happens when gazeInteractive is false or the button is disabled', (tester) async {
      var taps = 0;
      final h = await _mount(tester, [
        _button(rect: _a, onTap: () => taps++, dwellMs: 200, gazeInteractive: false),
        Positioned.fromRect(
          rect: _b,
          child: GazeButton(properties: GazeButtonProperties(route: _route, animationDuration: 200)),
        ),
      ]);
      await h.look(_a.center, 1000);
      await h.look(_b.center, 1000);
      expect(taps, 0);
      expect(h.state.snap.view.value.targetRect, isNull);
      await h.settle();
    });

    testWidgets('a short gap keeps the target, the gaze going silent for gazeLossMs drops the dwell', (tester) async {
      var taps = 0;
      final h = await _mount(tester, [_button(rect: _a, onTap: () => taps++, dwellMs: 600)]);
      await h.look(_a.center, 400);
      expect(h.state.snap.view.value.targetRect, isNotNull);
      await tester.pump(const Duration(milliseconds: 300));
      expect(h.state.snap.view.value.targetRect, isNotNull, reason: 'a blink-sized gap keeps the held target');
      await tester.pump(const Duration(milliseconds: 300));
      expect(h.state.snap.view.value.targetRect, isNull);
      h.nowMs += 600;
      await h.look(_a.center, 400);
      expect(taps, 0, reason: 'the dwell restarted after the silence');
      await h.settle();
    });

    testWidgets('the keyboard group uses the keyboard dwell setting', (tester) async {
      var keys = 0;
      var buttons = 0;
      final h = await _mount(
        tester,
        [_button(rect: _a, onTap: () => keys++, group: GazeDwellGroup.keyboard), _button(rect: _b, onTap: () => buttons++)],
        prefs: {'gazeInteractiveDuration': 1500, 'gazeInteractiveKeyboardDuration': 400},
      );
      await h.look(_a.center, 600);
      expect(keys, 1);
      await h.look(_b.center, 600);
      expect(buttons, 0, reason: 'the standard group still has to wait for 1500 ms');
      await h.look(_b.center, 1200);
      expect(buttons, 1);
      await h.settle();
    });

    testWidgets('the dwell override of the element wins over the group setting', (tester) async {
      var taps = 0;
      final h = await _mount(
        tester,
        [_button(rect: _a, onTap: () => taps++, dwellMs: 300)],
        prefs: {'gazeInteractiveDuration': 1800},
      );
      await h.look(_a.center, 500);
      expect(taps, 1);
      await h.settle();
    });

    testWidgets('a reselectable key repeats with acceleration while the gaze stays', (tester) async {
      final firedAt = <int>[];
      late _Harness h;
      h = await _mount(
        tester,
        [_button(rect: _a, onTap: () => firedAt.add(h.nowMs), dwellMs: 1000, reselectable: true)],
        prefs: {'gazeInteractiveReselectionAcceleration': 0.5},
      );
      final start = h.nowMs;
      await h.look(_a.center, 3000);
      expect(firedAt.length, greaterThanOrEqualTo(4));
      final gaps = [for (var i = 1; i < firedAt.length; i++) firedAt[i] - firedAt[i - 1]];
      expect(firedAt.first - start, closeTo(1000, 60));
      expect(gaps.first, closeTo(500, 60), reason: 'the second dwell is halved');
      expect(gaps[1], closeTo(400, 60), reason: 'the third is floored at the minimum dwell');
      await h.settle();
    });

    testWidgets('snapRepeat repeats a non-reselectable button after the recovery wait', (tester) async {
      var taps = 0;
      final h = await _mount(
        tester,
        [_button(rect: _a, onTap: () => taps++, dwellMs: 400)],
        prefs: {'gazeInteractiveRecoverTime': 1000},
      );
      h.state.snapRepeat = true;
      await h.look(_a.center, 600);
      expect(taps, 1);
      await h.look(_a.center, 3000);
      expect(taps, greaterThanOrEqualTo(3));
      await h.settle();
    });

    testWidgets('only one of two overlapping buttons fires: the smaller one under the gaze', (tester) async {
      var big = 0;
      var small = 0;
      final h = await _mount(tester, [
        _button(rect: const Rect.fromLTWH(0, 0, 400, 400), onTap: () => big++, dwellMs: 300),
        _button(rect: const Rect.fromLTWH(100, 100, 100, 100), onTap: () => small++, dwellMs: 300),
      ]);
      await h.look(const Offset(150, 150), 800);
      expect(big, 0);
      expect(small, 1);
      await h.settle();
    });

    testWidgets('the elements dwell resolves through the clock hook: a frozen clock never fires', (tester) async {
      var taps = 0;
      final h = await _mount(tester, [_button(rect: _a, onTap: () => taps++, dwellMs: 300)]);
      for (var i = 0; i < 30; i++) {
        h.state.onGaze(_a.center);
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(taps, 0);
      await h.settle();
    });
  });

  group('without a pointer view', () {
    testWidgets('the snap runtime still gets the gaze from onGaze', (tester) async {
      var taps = 0;
      final h = await _mount(tester, [_button(rect: _a, onTap: () => taps++, dwellMs: 300)], pointerView: false);
      await h.look(_a.center, 600);
      expect(taps, 1);
      await h.settle();
    });
  });

  group('snapActive', () {
    testWidgets('false: nothing is activated by gaze, the old passive pointer is drawn, onActivate still works', (tester) async {
      var taps = 0;
      final h = await _mount(tester, [_button(rect: _a, onTap: () => taps++, dwellMs: 200)]);
      h.state.snapActive = false;
      await tester.pump(const Duration(milliseconds: 1));
      await h.look(_a.center, 1500);
      expect(taps, 0);
      expect(h.state.snap.view.value.targetRect, isNull);
      expect(find.byType(PointerCircle), findsOneWidget);
      expect(find.byType(GazeSnapHighlight), findsNothing);
      // The hit-test sweep never enters selectables: an external driver activates them through onActivate.
      expect(h.state.currentGazeViews.where((e) => e.type == GazeElementType.selectable), isEmpty);
      final element = h.state.registeredElements.singleWhere((e) => e.type == GazeElementType.selectable);
      element.onActivate!();
      expect(taps, 1);
      await h.settle();
    });

    testWidgets('true (default): the snap highlight replaces the passive circle', (tester) async {
      final h = await _mount(tester, [_button(rect: _a, onTap: () {}, dwellMs: 600)]);
      expect(h.state.snapActive, isTrue);
      expect(find.byType(PointerCircle), findsNothing);
      expect(find.byType(GazeSnapHighlight), findsOneWidget);
      await h.settle();
    });

    testWidgets('switching it off while a target is held resets the engine and hides the box', (tester) async {
      final h = await _mount(tester, [_button(rect: _a, onTap: () {}, dwellMs: 600)]);
      await h.look(_a.center, 300);
      expect(h.state.snap.view.value.targetRect, isNotNull);
      h.state.snapActive = false;
      expect(h.state.snap.view.value.targetRect, isNull);
      expect(h.state.snap.view.value.progress, 0);
      await tester.pump(const Duration(milliseconds: 1));
      await h.settle();
      expect(find.byType(GazeSnapHighlightBox), findsNothing);
    });
  });

  group('snap visuals', () {
    testWidgets('a GazeSnapHighlightBox sits on the button while it is snapped and the ring while free', (tester) async {
      final h = await _mount(tester, [_button(rect: _a, onTap: () {}, dwellMs: 1500)]);
      await h.look(const Offset(600, 400), 200);
      expect(find.byType(GazeSnapHighlightBox), findsNothing);
      expect(find.byType(GazePointerRing), findsOneWidget);
      await h.look(_a.center, 400);
      expect(find.byType(GazeSnapHighlightBox), findsOneWidget);
      expect(find.byType(GazePointerRing), findsNothing);
      final box = tester.getRect(find.byType(GazeSnapHighlightBox));
      expect(box.center.dx, closeTo(_a.center.dx, 1));
      expect(box.center.dy, closeTo(_a.center.dy, 1));
      expect(box.contains(_a.topLeft), isTrue);
      expect(box.width, greaterThanOrEqualTo(_a.width));
      await h.settle();
    });

    testWidgets('the pointer style of the settings is drawn, also when the host sets it in memory', (tester) async {
      final h = await _mount(tester, [_button(rect: _a, onTap: () {}, dwellMs: 1500)]);
      await h.state.editSettings((s) => s.copyWith(pointerStyle: const GazePointerStyle(colorArgb: 0xFF00BCD4, size: 30)), persist: false);
      await tester.pump(const Duration(milliseconds: 1));
      await h.look(const Offset(600, 400), 100);
      expect(tester.getSize(find.byType(GazePointerRing)), const Size.square(30));
      await tester.runAsync(() => h.state.ref.read(h.state.settings.notifier).edit((s) => s.copyWith(pointerStyle: const GazePointerStyle(size: 44))));
      await tester.pump(const Duration(milliseconds: 1));
      await h.look(const Offset(600, 400), 100);
      expect(tester.getSize(find.byType(GazePointerRing)), const Size.square(44), reason: 'the pointer style setting');
      expect(h.state.ref.read(h.state.pointerStyleSetting).size, 44);
      await h.settle();
    });

    testWidgets('the snap view carries the corner radius of the snapped button', (tester) async {
      final h = await _mount(tester, [
        _button(rect: _a, onTap: () {}, dwellMs: 600, borderRadius: BorderRadius.circular(999)),
        _button(rect: _b, onTap: () {}, dwellMs: 600),
      ]);
      expect(h.state.snap.view.value.targetBorderRadius, isNull);
      await h.look(_a.center, 100);
      expect(h.state.snap.view.value.targetBorderRadius, BorderRadius.circular(999));
      await h.look(_b.center, 300);
      expect(h.state.snap.view.value.targetRect, _b);
      expect(h.state.snap.view.value.targetBorderRadius, BorderRadius.circular(20));
      await h.settle();
    });

    testWidgets('the snap view carries the raw gaze, the dwell progress and bumps fireTick on a fire', (tester) async {
      final h = await _mount(tester, [_button(rect: _a, onTap: () {}, dwellMs: 600)]);
      await h.look(_a.center + const Offset(30, 10), 300);
      final view = h.state.snap.view.value;
      expect(view.targetRect, _a);
      expect(view.rawGaze, _a.center + const Offset(30, 10));
      expect(view.progress, closeTo(0.5, 0.1));
      expect(view.fireTick, 0);
      await h.look(_a.center, 500);
      expect(h.state.snap.view.value.fireTick, 1);
      await h.settle();
    });
  });

  group('hit-test sweep', () {
    testWidgets('still enters a GazeView while the snap runtime handles the selectables', (tester) async {
      var entered = 0;
      var left = 0;
      var taps = 0;
      final h = await _mount(
        tester,
        [_button(rect: _a, onTap: () => taps++, dwellMs: 300)],
        extra: Positioned.fromRect(
          rect: _b,
          child: GazeView(route: _route, onGazeEnter: () => entered++, onGazeLeave: () => left++, child: const SizedBox.expand()),
        ),
      );
      await h.look(_b.center, 200);
      expect(entered, 1);
      expect(h.state.currentGazeViews.where((e) => e.type == GazeElementType.all), hasLength(1));
      // The snap runtime owns the button: the sweep never enters it.
      await h.look(_a.center, 600);
      expect(left, 1);
      expect(taps, 1);
      expect(h.state.currentGazeViews.where((e) => e.type == GazeElementType.selectable), isEmpty);
      await h.settle();
    });
  });
}
