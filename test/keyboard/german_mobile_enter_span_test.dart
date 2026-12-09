//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/keyboard/layouts/german_mobile_layout.dart';
import 'package:gaze_interactive/src/keyboard/layouts/gaze_keyboard_row_span.dart';

const _width = 1300.0;
const _height = 360.0;
const _unit = _width / 13;

GazeKeyboardState _state(GazeKeyboardType type) => GazeKeyboardState(
  controller: TextEditingController(),
  route: 'test',
  type: type,
  language: GazeKeyboardLanguage.german,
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

void main() {
  testWidgets('the editor Enter key is one tall key over rows 2 and 3 at the right edge, one unit wide', (tester) async {
    await _pump(tester, _state(GazeKeyboardType.editor));
    const rowHeight = _height / 3;
    final enter = _rect(tester, type: GazeKeyType.enter);
    final q = _rect(tester, content: 'q');
    final a = _rect(tester, content: 'a');
    final oe = _rect(tester, content: 'ö');
    final ae = _rect(tester, content: 'ä');
    final shift = _rect(tester, type: GazeKeyType.shift);
    final signs = _rect(tester, type: GazeKeyType.signs);
    final spaceBar = _rect(tester, content: ' ');

    expect(find.byWidgetPredicate((w) => w is GazeKey && w.type == GazeKeyType.enter), findsOneWidget);
    expect(find.byType(GazeKeyboardRowSpan), findsOneWidget);
    expect(enter.top, closeTo(a.top, 0.5));
    expect(enter.bottom, closeTo(ae.bottom, 0.5));
    expect(enter.bottom, closeTo(_height, 0.5));
    expect(enter.height, closeTo(2 * rowHeight, 0.5));
    expect(enter.right, closeTo(_width, 0.5));
    expect(enter.width, closeTo(_unit, 0.5));
    expect(enter.left, closeTo(12 * _unit, 0.5));

    // ö ends row 2 and ä ends row 3, both directly left of Enter.
    expect(oe.right, closeTo(enter.left, 0.5));
    expect(oe.top, closeTo(a.top, 0.5));
    expect(ae.right, closeTo(enter.left, 0.5));
    expect(ae.top, closeTo(a.top + rowHeight, 0.5));
    expect(ae.width, closeTo(_unit, 0.5));

    // Row 1 is unchanged (13 units) and the rows keep the height of a normal row.
    expect(q.height, closeTo(rowHeight, 0.5));
    expect(a.top - q.top, closeTo(rowHeight, 0.5));
    expect(_rect(tester, content: 'ü').right, closeTo(_width, 0.5));
    expect(shift.width, closeTo(2 * _unit, 0.5));
    expect(signs.width, closeTo(2 * _unit, 0.5));
    expect(spaceBar.width, closeTo(2 * _unit, 0.5));
  });

  testWidgets('in the editor, y sits under a and the second row has no ä', (tester) async {
    await _pump(tester, _state(GazeKeyboardType.editor));
    final a = _rect(tester, content: 'a');
    final y = _rect(tester, content: 'y');
    expect(y.left, closeTo(a.left, 0.5));
    expect(y.top, greaterThan(a.top));
    expect(_rect(tester, type: GazeKeyType.signs).left, closeTo(0, 0.5));
  });

  testWidgets('the editor layout is measured as 13 columns and 3 rows', (tester) async {
    final state = _state(GazeKeyboardType.editor);
    expect(GazeKeyboardLayouts.keyColumns(state), 13);
    expect(GazeKeyboardLayouts.rowCount(state), 3);
    expect(germanMobileLayout(state), hasLength(2));
  });

  for (final type in [GazeKeyboardType.extended, GazeKeyboardType.email]) {
    testWidgets('${type.name} keeps its three plain rows with ä at the end of row 2', (tester) async {
      final state = _state(type);
      expect(germanMobileLayout(state), hasLength(3));
      expect(GazeKeyboardLayouts.rowCount(state), 3);
      await _pump(tester, state);
      expect(find.byType(GazeKeyboardRowSpan), findsNothing);
      expect(find.byWidgetPredicate((w) => w is GazeKey && w.type == GazeKeyType.enter), findsNothing);
      final q = _rect(tester, content: 'q');
      final a = _rect(tester, content: 'a');
      final ae = _rect(tester, content: 'ä');
      final oe = _rect(tester, content: 'ö');
      final m = _rect(tester, content: 'm');
      expect(ae.top, closeTo(a.top, 0.5));
      expect(ae.left, closeTo(oe.right, 0.5));
      expect(m.top, closeTo(a.top + _height / 3, 0.5));
      expect(a.top - q.top, closeTo(_height / 3, 0.5));
    });
  }
}
