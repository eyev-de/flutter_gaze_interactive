//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';

const _steps = [10, 20, 30, 40];

const _theme = GazeTheme(
  accent: Color(0xFF00AA00),
  surface: Color(0xFF101010),
  onSurface: Color(0xFFEEEEEE),
  disabledContent: Color(0xFF555555),
  panel: Color(0xFF666666),
  destructive: Color(0xFF777777),
  disabledButton: Color(0xFF999999),
  scrollIndicator: Color(0xFFAAAAAA),
  scrollIndicatorIcon: Color(0xFFBBBBBB),
  scrollIndicatorActiveIcon: Color(0xFFCCCCCC),
);

class _Harness {
  _Harness(this.state, this.changes);

  final GazeInteractiveState state;
  final List<int> changes;
}

Future<_Harness> _mount(
  WidgetTester tester, {
  required int value,
  List<int> values = _steps,
  bool enabled = true,
  ThemeData? theme,
  Widget Function(GazeSlider slider)? replace,
}) async {
  final state = GazeInteractiveState(settingsStore: InMemoryGazeSettingsStore());
  final changes = <int>[];
  final slider = GazeSlider(
    route: 'test',
    values: values,
    value: value,
    enabled: enabled,
    onChanged: changes.add,
    stepBuilder: (context, step) => Text('${step.value}'),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [gazeInteractiveProvider.overrideWithValue(state)],
      child: MaterialApp(
        theme: theme,
        home: Scaffold(body: Center(child: replace?.call(slider) ?? slider)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Harness(state, changes);
}

List<GazeButton> _buttons(WidgetTester tester) => tester.widgetList<GazeButton>(find.byType(GazeButton)).toList();

double _scaleOf(WidgetTester tester, int index) {
  final scale = find.ancestor(of: find.byType(GazeButton).at(index), matching: find.byType(AnimatedScale));
  return tester.widget<AnimatedScale>(scale.first).scale;
}

void main() {
  group('selection', () {
    testWidgets('the step nearest to the value is selected', (tester) async {
      await _mount(tester, value: 20);
      expect([for (var i = 0; i < 4; i++) _scaleOf(tester, i)], [1, GazeSliderSizes.selectedScale, 1, 1]);
    });

    testWidgets('a value between two steps selects the nearest one', (tester) async {
      await _mount(tester, value: 33);
      expect([for (var i = 0; i < 4; i++) _scaleOf(tester, i)], [1, 1, GazeSliderSizes.selectedScale, 1]);
    });

    testWidgets('a value above the maximum selects the last step, one below the minimum the first', (tester) async {
      await _mount(tester, value: 999);
      expect(_scaleOf(tester, 3), GazeSliderSizes.selectedScale);
      await _mount(tester, value: -5);
      expect(_scaleOf(tester, 0), GazeSliderSizes.selectedScale);
    });

    testWidgets('descending values select by distance as well', (tester) async {
      await _mount(tester, value: 18, values: [30, 18, 5]);
      expect([for (var i = 0; i < 3; i++) _scaleOf(tester, i)], [1, GazeSliderSizes.selectedScale, 1]);
    });

    test('range lists every step from min to max and never passes max', () {
      GazeSlider range(int min, int max, int step) => GazeSlider.range(route: 'r', min: min, max: max, step: step, value: min, onChanged: (_) {});
      expect(range(0, 100, 25).values, [0, 25, 50, 75, 100]);
      expect(range(0, 10, 4).values, [0, 4, 8]);
      expect(range(5, 5, 1).values, [5]);
    });

    testWidgets('range builds one button per step', (tester) async {
      await _mount(
        tester,
        value: 50,
        replace: (_) => GazeSlider.range(route: 'test', min: 0, max: 100, step: 25, value: 50, onChanged: (_) {}),
      );
      expect(find.byType(GazeButton), findsNWidgets(5));
    });
  });

  group('activation', () {
    testWidgets('tapping a step reports its value', (tester) async {
      final h = await _mount(tester, value: 10);
      await tester.tap(find.text('30'));
      await tester.pump();
      expect(h.changes, [30]);
    });

    testWidgets('activating a step through onActivate (snap dwell) reports its value', (tester) async {
      final h = await _mount(tester, value: 10);
      final steps = h.state.registeredElements.where((e) => e.type == GazeElementType.selectable).toList();
      expect(steps, hasLength(4));
      steps[3].onActivate!();
      expect(h.changes, [40]);
    });

    testWidgets('the step of the current value does nothing and is not gaze interactive', (tester) async {
      final h = await _mount(tester, value: 20);
      await tester.tap(find.text('20'));
      await tester.pump();
      expect(h.changes, isEmpty);
      expect([for (final b in _buttons(tester)) b.properties.gazeInteractive], [true, false, true, true]);
    });

    testWidgets('a value between steps still lets the nearest step be activated', (tester) async {
      final h = await _mount(tester, value: 33);
      await tester.tap(find.text('30'));
      await tester.pump();
      expect(h.changes, [30]);
    });

    testWidgets('a disabled slider ignores taps and gaze', (tester) async {
      final h = await _mount(tester, value: 10, enabled: false);
      await tester.tap(find.text('30'), warnIfMissed: false);
      await tester.pump();
      h.state.registeredElements.where((e) => e.type == GazeElementType.selectable).forEach((e) => e.onActivate!());
      expect(h.changes, isEmpty);
      expect(_buttons(tester).any((b) => b.properties.gazeInteractive), isFalse);
    });
  });

  group('look', () {
    testWidgets('the selected step is filled with the content color, reached ones with the accent, the others are outlined', (tester) async {
      await _mount(tester, value: 30, theme: ThemeData(extensions: [_theme]));
      final buttons = _buttons(tester);
      expect(buttons[2].color, _theme.onSurface);
      expect(buttons[0].color, _theme.accent);
      expect(buttons[1].color, _theme.accent);
      expect(buttons[3].color, Color.alphaBlend(_theme.accent.withValues(alpha: 0.08), _theme.surface));
      expect(buttons[3].properties.borderColor, _theme.accent);
      expect(buttons[2].properties.borderColor!.a, 0);
      expect(buttons[0].properties.borderColor!.a, 0);
    });

    testWidgets('without a GazeTheme the colors come from the ColorScheme', (tester) async {
      final scheme = ColorScheme.fromSeed(seedColor: Colors.purple);
      await _mount(tester, value: 20, theme: ThemeData(colorScheme: scheme));
      final buttons = _buttons(tester);
      expect(buttons[1].color, scheme.onSurface);
      expect(buttons[0].color, scheme.primary);
    });

    testWidgets('a disabled slider is dimmed with explicit label colors', (tester) async {
      await _mount(tester, value: 20, enabled: false, theme: ThemeData(extensions: [_theme]));
      final buttons = _buttons(tester);
      expect(buttons[1].color, Color.alphaBlend(_theme.onSurface.withValues(alpha: 0.3), _theme.surface));
      expect(buttons[3].color, Color.alphaBlend(_theme.accent.withValues(alpha: 0.10), _theme.surface));
    });

    testWidgets('the selected label is larger and bold', (tester) async {
      await _mount(tester, value: 20);
      TextStyle styleOf(String text) => DefaultTextStyle.of(tester.element(find.text(text))).style;
      expect(styleOf('20').fontSize, 15);
      expect(styleOf('20').fontWeight, FontWeight.w700);
      expect(styleOf('10').fontSize, 12);
    });

    testWidgets('the selected step shows its icon larger', (tester) async {
      await _mount(
        tester,
        value: 20,
        replace: (s) => GazeSlider(route: 'test', values: _steps, value: 20, onChanged: (_) {}, stepBuilder: (_, step) => const Icon(Icons.star)),
      );
      expect(IconTheme.of(tester.element(find.byIcon(Icons.star).at(1))).size, 28);
      expect(IconTheme.of(tester.element(find.byIcon(Icons.star).at(0))).size, isNot(28));
    });
  });

  group('snap target shape', () {
    testWidgets('every step is a circle: the registered radius is half the step size', (tester) async {
      final h = await _mount(
        tester,
        value: 20,
        replace: (s) => GazeSlider(route: 'test', values: _steps, value: 20, onChanged: (_) {}),
      );
      final steps = h.state.registeredElements.where((e) => e.type == GazeElementType.selectable).toList();
      expect(steps, hasLength(4));
      for (final step in steps) {
        expect(step.visualBorderRadius, BorderRadius.circular(28));
      }
      for (final button in _buttons(tester)) {
        expect(button.properties.borderRadius, BorderRadius.circular(28));
      }
    });

    testWidgets('a wider step is a pill: the radius stays half the height', (tester) async {
      await _mount(
        tester,
        value: 20,
        replace: (s) => GazeSlider(route: 'test', values: _steps, value: 20, onChanged: (_) {}, sizes: const GazeSliderSizes(stepSize: 40, stepWidthFactor: 2)),
      );
      final size = tester.getSize(find.byType(GazeButton).first);
      expect(size, const Size(80, 40));
      expect(_buttons(tester).first.properties.borderRadius, BorderRadius.circular(20));
    });
  });

  group('layout', () {
    testWidgets('horizontal: the first step is on the left, the edge inset leaves room for the scaled step', (tester) async {
      await _mount(tester, value: 20);
      final rects = [for (var i = 0; i < 4; i++) tester.getRect(find.byType(GazeButton).at(i))];
      expect(rects.map((r) => r.left).toList()..sort(), rects.map((r) => r.left).toList());
      final slider = tester.getRect(find.byType(GazeSlider));
      expect(rects.first.left - slider.left, closeTo(GazeSliderSizes.edgeInsetFor(56), 0.01));
    });

    testWidgets('vertical: the first step is at the bottom and the steps shrink to fit the height', (tester) async {
      await _mount(
        tester,
        value: 20,
        replace: (s) => SizedBox(
          height: 200,
          child: GazeSlider(route: 'test', values: _steps, value: 20, onChanged: (_) {}, axis: Axis.vertical),
        ),
      );
      final rects = [for (var i = 0; i < 4; i++) tester.getRect(find.byType(GazeButton).at(i))];
      expect(rects.first.top, greaterThan(rects.last.top));
      expect(rects.first.height, lessThan(56));
      final slider = tester.getRect(find.byType(GazeSlider));
      expect(slider.height, 200);
      expect(rects.first.bottom, closeTo(slider.bottom - GazeSliderSizes.edgeInsetFor(rects.first.height), 0.01));
    });
  });

  group('defaultValue', () {
    Future<List<int>> mountDefault(WidgetTester tester, {int? defaultValue, int value = 20}) async {
      final h = await _mount(
        tester,
        value: value,
        replace: (s) => GazeSlider(route: 'test', values: _steps, value: value, onChanged: s.onChanged, stepBuilder: s.stepBuilder, defaultValue: defaultValue),
      );
      return h.changes;
    }

    testWidgets('there is no reset icon without defaultValue', (tester) async {
      await mountDefault(tester);
      expect(find.byIcon(Icons.restart_alt), findsNothing);
      expect(find.byIcon(CupertinoIcons.arrow_counterclockwise), findsNothing);
      for (final v in _steps) {
        expect(find.text('$v'), findsOneWidget);
      }
    });

    testWidgets('the default step shows the icon instead of its label while the value differs', (tester) async {
      await mountDefault(tester, defaultValue: 40);
      expect(find.byIcon(Icons.restart_alt), findsOneWidget);
      expect(find.text('40'), findsNothing);
      expect(find.byType(GazeButton), findsNWidgets(4));
      expect(find.descendant(of: find.byType(GazeButton).at(3), matching: find.byIcon(Icons.restart_alt)), findsOneWidget);
      expect(_scaleOf(tester, 3), 1);
    });

    testWidgets('the default step shows its label when the value is the default', (tester) async {
      await mountDefault(tester, defaultValue: 20);
      expect(find.byIcon(Icons.restart_alt), findsNothing);
      expect(find.text('20'), findsOneWidget);
      expect(_scaleOf(tester, 1), GazeSliderSizes.selectedScale);
    });

    testWidgets('selecting the icon step calls onChanged with the default', (tester) async {
      final changes = await mountDefault(tester, defaultValue: 40);
      await tester.tap(find.byIcon(Icons.restart_alt));
      await tester.pump();
      expect(changes, [40]);
    });

    testWidgets('the icon depends on the platform', (tester) async {
      try {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        await mountDefault(tester, defaultValue: 40);
        expect(find.byIcon(CupertinoIcons.arrow_counterclockwise), findsOneWidget);
        expect(find.byIcon(Icons.restart_alt), findsNothing);
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        await mountDefault(tester, defaultValue: 40);
        expect(find.byIcon(Icons.restart_alt), findsOneWidget);
        expect(find.byIcon(CupertinoIcons.arrow_counterclockwise), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('a default that is not one of the values asserts', (tester) async {
      await mountDefault(tester, defaultValue: 15);
      expect(tester.takeException(), isA<AssertionError>());
    });
  });
}
