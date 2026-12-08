//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';

/// `ThemeData.primaryColor` / `ColorScheme.primary` differ from [GazeTheme.accent] on purpose: the widgets must only follow the latter.
const _materialPrimary = Color(0xFFCC0000);
const _theme = GazeTheme(
  accent: Color(0xFF00AA00),
  surface: Color(0xFF202020),
  onSurface: Color(0xFFEEEEEE),
  disabledContent: Color(0xFF777777),
  panel: Color(0xFF303030),
  destructive: Color(0xFFCC2222),
  disabledButton: Color(0xFF444455),
  scrollIndicator: Color(0xFFFFFFFF),
  scrollIndicatorIcon: Color(0xFFAAAAAA),
  scrollIndicatorActiveIcon: Color(0xFF000000),
);

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.binding.setSurfaceSize(const Size(1400, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: InMemoryGazeSettingsStore()))],
      child: MaterialApp(
        theme: ThemeData(
          primaryColor: _materialPrimary,
          colorScheme: ColorScheme.dark(primary: _materialPrimary, onPrimary: Colors.white, surface: _theme.surface),
          extensions: const [_theme],
        ),
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pump();
}

Finder _buttonWithText(String text) => find.ancestor(of: find.text(text), matching: find.byType(GazeButton)).first;

Color? _textColor(WidgetTester tester, String text) => tester.widget<Text>(find.text(text).first).style?.color;

void main() {
  testWidgets('date picker: selected day, today border and select button use GazeTheme.accent', (tester) async {
    final today = DateTime.now();
    await _pump(tester, GazeDatePicker(initialDate: DateTime(today.year, today.month, 15), firstDate: DateTime(2000), lastDate: DateTime(2100), route: 'test'));
    final day = tester.widget<GazeButton>(_buttonWithText('15'));
    expect(day.color, _theme.accent);
    // Dimmed (not actionable) selected day: the content is picked for the dimmed accent over the panel.
    expect(_textColor(tester, '15'), _theme.contentOn(Color.alphaBlend(_theme.accent.withValues(alpha: 0.3), _theme.panel)));
    final select = tester.widget<GazeButton>(_buttonWithText('Select'));
    expect(select.color, _theme.accent);
    expect(_textColor(tester, 'Select'), _theme.contentOn(_theme.accent));
    // An unselected day is transparent with the panel content color.
    final other = tester.widget<GazeButton>(_buttonWithText('16'));
    expect(other.color, Colors.transparent);
    expect(_textColor(tester, '16'), _theme.onSurface);
    // The year button of the header has the accent border.
    final decorated = tester.widgetList<Container>(find.byType(Container)).where((c) {
      final decoration = c.decoration;
      return decoration is BoxDecoration && decoration.border is Border && (decoration.border! as Border).top.color == _theme.accent;
    });
    expect(decorated, isNotEmpty);
    // Header, weekday and month texts take the panel content color, not the primaryTextTheme color.
    expect(tester.widget<Text>(find.text('MON').first).style?.color, _theme.onSurface);
  });

  testWidgets('date picker: the selected year uses GazeTheme.accent with its content color', (tester) async {
    await _pump(tester, GazeDatePicker(initialDate: DateTime(2024, 6, 15), firstDate: DateTime(2000), lastDate: DateTime(2100), route: 'test'));
    // The year grid is built (off screen) next to the month view; its cell is the button with the year as its only text.
    final yearButton = tester.widget<GazeButton>(_buttonWithText('2024'));
    expect(yearButton.color, _theme.accent);
    expect(tester.widget<Text>(find.text('2024').first).style?.color, _theme.contentOn(_theme.accent));
    final other = tester.widget<GazeButton>(_buttonWithText('2023'));
    expect(other.color, Colors.transparent);
    expect(tester.widget<Text>(find.text('2023').first).style?.color, _theme.onSurface);
  });

  testWidgets('toggle buttons: the default pill color is GazeTheme.accent, the content follows contentOn', (tester) async {
    await _pump(
      tester,
      GazeToggleButtons.horizontal(
        route: 'test',
        buttons: [
          GazeToggleButton(label: const Text('A'), active: true, onTap: () {}),
          GazeToggleButton(label: const Text('B'), active: false, onTap: () {}),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    final pills = find.descendant(
      of: find.byType(GazeToggleButtons),
      matching: find.byWidgetPredicate((w) => w is DecoratedBox && w.decoration is BoxDecoration && (w.decoration as BoxDecoration).color == _theme.accent),
    );
    expect(pills, findsOneWidget);
    // Under the pill: contrast color of the accent; the other segment: contrast color of the surface (the track).
    expect(_textColor(tester, 'A'), _theme.contentOn(_theme.accent));
    expect(_textColor(tester, 'B'), _theme.contentOn(_theme.surface));
  });

  testWidgets('toggle buttons: an explicit color wins over GazeTheme.accent', (tester) async {
    const custom = Color(0xFFFFEE00);
    await _pump(
      tester,
      GazeToggleButtons.horizontal(
        route: 'test',
        color: custom,
        buttons: [
          GazeToggleButton(label: const Text('A'), active: true, onTap: () {}),
          GazeToggleButton(label: const Text('B'), active: false, onTap: () {}),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(_textColor(tester, 'A'), _theme.contentOn(custom));
  });

  testWidgets('text field: the visibility button uses accent and contentOn when enabled', (tester) async {
    await _pump(
      tester,
      GazeTextField(controller: TextEditingController(), focusNode: FocusNode(), route: 'test', properties: GazeTextFieldProperties(obscureText: true)),
    );
    final button = tester.widget<GazeButton>(find.byType(GazeButton));
    expect(button.color, _theme.accent);
    expect(button.properties.gazeInteractive, isTrue);
    expect(tester.widget<Icon>(find.byType(Icon)).color, _theme.contentOn(_theme.accent));
  });

  testWidgets('text field: the disabled visibility button shows disabledButton and disabledContent', (tester) async {
    await _pump(
      tester,
      GazeTextField(
        controller: TextEditingController(),
        focusNode: FocusNode(),
        route: 'test',
        properties: GazeTextFieldProperties(obscureText: true, enabled: false),
      ),
    );
    final button = tester.widget<GazeButton>(find.byType(GazeButton));
    expect(button.color, _theme.disabledButton);
    expect(button.disabledColor, _theme.disabledButton);
    expect(button.properties.gazeInteractive, isFalse);
    expect(tester.widget<Icon>(find.byType(Icon)).color, _theme.disabledContent);
  });

  testWidgets('GazeTarget: the adaptive foreground is GazeTheme.contentOn(background)', (tester) async {
    for (final background in [const Color(0xFF111111), const Color(0xFFEEEEEE), const Color(0x66FFFFFF)]) {
      await _pump(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: GazeButton(
            color: background,
            onTap: () {},
            properties: GazeButtonProperties(route: 'test', adaptiveForeground: true, text: const Text('Hello')),
          ),
        ),
      );
      final style = DefaultTextStyle.of(tester.element(find.text('Hello')));
      expect(style.style.color, _theme.contentOn(background), reason: '$background');
      expect(IconTheme.of(tester.element(find.text('Hello'))).color, _theme.contentOn(background), reason: '$background');
    }
  });
}
