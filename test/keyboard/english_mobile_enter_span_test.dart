//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/keyboard/layouts/english_mobile_layout.dart';
import 'package:gaze_interactive/src/keyboard/layouts/gaze_keyboard_row_span.dart';

const _width = 1200.0;
const _height = 360.0;
const _unit = _width / 12;

GazeKeyboardState _state(GazeKeyboardType type) => GazeKeyboardState(
  controller: TextEditingController(),
  route: 'test',
  type: type,
  language: GazeKeyboardLanguage.english,
  selectedKeyboardPlatformType: GazeKeyboardPlatformType.mobile,
);

Future<void> _pump(WidgetTester tester, GazeKeyboardState state) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(_width, 600);
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    ProviderScope(
      overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: GazeInMemorySettingsStore()))],
      child: MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: _width,
              height: _height,
              child: GazeKeyboardWidget(state: state),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The rect of the single key whose (unshifted) text is [content] or whose type is [type].
Rect _rect(WidgetTester tester, {String? content, GazeKeyType? type}) {
  final finder = find.byWidgetPredicate((w) {
    if (w is! GazeKey) return false;
    if (type != null) return w.type == type;
    final shown = w.content;
    return (shown is GazeKeyVariants ? shown.normal : shown) == GazeKeyText(content!);
  });
  expect(finder, findsOneWidget);
  return tester.getRect(finder);
}

/// Switches the keyboard of [state] to the signs layer, and to its #+= layer when [shift] is set.
Future<void> _switchLayer(WidgetTester tester, GazeKeyboardState state, {required bool shift}) async {
  final container = ProviderScope.containerOf(tester.element(find.byType(GazeKeyboardWidget)));
  container.read(state.signsStateProvider.notifier).set(true);
  container.read(state.shiftStateProvider.notifier).set(shift);
  await tester.pump();
}

void main() {
  testWidgets('the editor Enter key is one tall key over rows 2 and 3 at the right edge', (tester) async {
    await _pump(tester, _state(GazeKeyboardType.editor));
    const rowHeight = _height / 3;
    final enter = _rect(tester, type: GazeKeyType.enter);
    final q = _rect(tester, content: 'q');
    final a = _rect(tester, content: 'a');
    final l = _rect(tester, content: 'l');
    final shift = _rect(tester, type: GazeKeyType.shift);
    final spaceBar = _rect(tester, content: ' ');
    final m = _rect(tester, content: 'm');

    expect(find.byWidgetPredicate((w) => w is GazeKey && w.type == GazeKeyType.enter), findsOneWidget);
    expect(find.byType(GazeKeyboardRowSpan), findsOneWidget);
    expect(enter.top, closeTo(a.top, 0.5));
    expect(enter.bottom, closeTo(m.bottom, 0.5));
    expect(enter.bottom, closeTo(_height, 0.5));
    expect(enter.height, closeTo(2 * rowHeight, 0.5));
    expect(enter.right, closeTo(_width, 0.5));
    expect(enter.width, closeTo(_unit, 0.5));
    // Same gap to the keys next to it as between two neighbouring keys (2 px padding each side).
    expect(enter.left - l.right, closeTo(0, 0.5));
    expect(enter.left, closeTo(11 * _unit, 0.5));

    // The rows keep the height of a normal row.
    expect(q.height, closeTo(rowHeight, 0.5));
    expect(a.height, closeTo(rowHeight, 0.5));
    expect(a.top - q.top, closeTo(rowHeight, 0.5));
    expect(m.height, closeTo(rowHeight, 0.5));
    expect(m.top - a.top, closeTo(rowHeight, 0.5));
    expect(shift.width, closeTo(2 * _unit, 0.5));
    expect(spaceBar.width, closeTo(2 * _unit, 0.5));
  });

  testWidgets('in the editor, row 3 moves one unit to the right: z sits under a and 123 is two units wide', (tester) async {
    await _pump(tester, _state(GazeKeyboardType.editor));
    final a = _rect(tester, content: 'a');
    final z = _rect(tester, content: 'z');
    final signs = _rect(tester, type: GazeKeyType.signs);
    expect(z.left, closeTo(a.left, 0.5));
    expect(signs.left, closeTo(0, 0.5));
    expect(signs.width, closeTo(2 * _unit, 0.5));
    expect(_rect(tester, content: 'm').right, closeTo(11 * _unit, 0.5));
  });

  testWidgets('the editor layout is measured as 12 columns and 3 rows', (tester) async {
    final state = _state(GazeKeyboardType.editor);
    expect(GazeKeyboardLayouts.keyColumns(state), 12);
    expect(GazeKeyboardLayouts.rowCount(state), 3);
    expect(englishMobileLayout(state), hasLength(2));
  });

  testWidgets('in the editor, the " of the signs layer sits on z and the bullet of the #+= layer on m (no key right of l)', (tester) async {
    final state = _state(GazeKeyboardType.editor);
    await _pump(tester, state);
    final z = _rect(tester, content: 'z');
    final m = _rect(tester, content: 'm');
    final l = _rect(tester, content: 'l');
    final enter = _rect(tester, type: GazeKeyType.enter);

    await _switchLayer(tester, state, shift: false);
    expect(find.text('"'), findsOneWidget);
    expect(z.contains(tester.getCenter(find.text('"'))), isTrue);
    expect(find.text('•'), findsNothing);

    await _switchLayer(tester, state, shift: true);
    expect(find.text('•'), findsOneWidget);
    expect(m.contains(tester.getCenter(find.text('•'))), isTrue);
    expect(find.text('"'), findsNothing);

    // Nothing sits between l and the tall Enter key.
    expect(enter.left - l.right, closeTo(0, 0.5));
  });

  testWidgets('extended keeps " and the bullet on the cell right of l and none on z or m', (tester) async {
    final state = _state(GazeKeyboardType.extended);
    await _pump(tester, state);
    final l = _rect(tester, content: 'l');
    final z = _rect(tester, content: 'z');
    final m = _rect(tester, content: 'm');

    await _switchLayer(tester, state, shift: false);
    expect(find.text('"'), findsOneWidget);
    final quote = tester.getCenter(find.text('"'));
    expect(quote.dx, greaterThan(l.right));
    expect(z.contains(quote), isFalse);

    await _switchLayer(tester, state, shift: true);
    expect(find.text('•'), findsOneWidget);
    final bullet = tester.getCenter(find.text('•'));
    expect(bullet.dx, greaterThan(l.right));
    expect(m.contains(bullet), isFalse);
  });

  for (final type in [GazeKeyboardType.extended, GazeKeyboardType.email]) {
    testWidgets('${type.name} keeps its three plain rows with the hide key in row 3', (tester) async {
      final state = _state(type);
      expect(englishMobileLayout(state), hasLength(3));
      expect(GazeKeyboardLayouts.rowCount(state), 3);
      expect(GazeKeyboardLayouts.keyColumns(state), 11);
      await _pump(tester, state);
      expect(find.byType(GazeKeyboardRowSpan), findsNothing);
      expect(find.byWidgetPredicate((w) => w is GazeKey && w.type == GazeKeyType.enter), findsNothing);
      final q = _rect(tester, content: 'q');
      final a = _rect(tester, content: 'a');
      final hide = _rect(tester, type: GazeKeyType.close);
      expect(hide.top, closeTo(a.top + a.height, 0.5));
      expect(hide.right, closeTo(_width, 0.5));
      expect(a.top - q.top, closeTo(_height / 3, 0.5));
      expect(_rect(tester, type: GazeKeyType.signs).left, closeTo(0, 0.5));
    });
  }
}
