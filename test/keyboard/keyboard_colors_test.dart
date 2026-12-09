//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/core/extensions.dart';
import 'package:gaze_interactive/src/theme/gaze_color_contrast.dart';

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

GazeKeyboardState _state() =>
    GazeKeyboardState(controller: TextEditingController(), route: 'test', selectedKeyboardPlatformType: GazeKeyboardPlatformType.desktop);

Future<void> _pump(WidgetTester tester, Widget child, {GazeTheme theme = _theme, Color primary = const Color(0xFF00BBBB)}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: GazeInMemorySettingsStore()))],
      child: MaterialApp(
        theme: ThemeData(primaryColor: primary, extensions: [theme]),
        home: Scaffold(
          body: SizedBox(width: 200, height: 100, child: Row(children: [child])),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('special keys use GazeTheme.accent, not ThemeData.primaryColor', (tester) async {
    final state = _state();
    for (final type in [GazeKeyType.shift, GazeKeyType.caps, GazeKeyType.signs, GazeKeyType.close, GazeKeyType.enter, GazeKeyType.tab]) {
      await _pump(tester, GazeKey(content: const GazeKeyIcon(Icons.keyboard_hide), type: type, keyboardState: state));
      expect(tester.widget<GazeButton>(find.byType(GazeButton)).color, _theme.accent, reason: '$type');
    }
    await _pump(tester, GazeKey(content: const GazeKeyText('a'), keyboardState: state));
    expect(tester.widget<GazeButton>(find.byType(GazeButton)).color, _theme.accent.disabled);
  });

  testWidgets('a key of the disabled keyboard shows the disabled look and is not gaze interactive', (tester) async {
    final state = _state();
    await _pump(tester, GazeKey(content: const GazeKeyIcon(Icons.keyboard_hide), type: GazeKeyType.shift, keyboardState: state));
    final container = ProviderScope.containerOf(tester.element(find.byType(GazeKey)));
    container.read(state.disableStateProvider.notifier).set(true);
    await tester.pump();
    final button = tester.widget<GazeButton>(find.byType(GazeButton));
    expect(button.color, _theme.disabledButton);
    expect(button.onTap, isNull);
    expect(button.properties.gazeInteractive, isFalse);
    expect(tester.widget<Icon>(find.byType(Icon)).color, _theme.disabledContent);
  });

  testWidgets('a disabled utility button shows disabledButton, disabledContent for icon and label and is not gaze interactive', (tester) async {
    final state = _state();
    // Nothing to undo: disabled.
    await _pump(
      tester,
      Expanded(
        child: GazeKeyboardUndoButton(state: state, node: FocusNode()),
      ),
    );
    final button = tester.widget<GazeButton>(find.byType(GazeButton));
    expect(button.color, _theme.disabledButton);
    expect(button.onTap, isNull);
    expect(button.properties.gazeInteractive, isFalse);
    expect(tester.widget<Icon>(find.byType(Icon)).color, _theme.disabledContent);
    expect(tester.widget<Text>(find.byType(Text)).style?.color, _theme.disabledContent);
  });

  testWidgets('delete buttons use the destructive color with readable content, disabled ones the disabled look', (tester) async {
    final state = _state();
    await _pump(
      tester,
      Expanded(
        child: GazeKeyboardDeleteButton(state: state, node: FocusNode()),
      ),
    );
    // Empty text: disabled.
    expect(tester.widget<GazeButton>(find.byType(GazeButton)).color, _theme.disabledButton);
    state.controller.text = 'abc';
    await tester.pump();
    final button = tester.widget<GazeButton>(find.byType(GazeButton));
    expect(button.color, _theme.destructive);
    expect(button.properties.gazeInteractive, isTrue);
    final content = _theme.destructive.onColor(theme: _theme);
    expect(tester.widget<Icon>(find.byType(Icon)).color, content);
    expect(tester.widget<Text>(find.byType(Text)).style?.color, content);
  });

  group('onColor', () {
    test('is dark on a light accent and light on a dark accent', () {
      const light = Color(0xFFFFE082);
      const dark = Color(0xFF1B5E20);
      expect(light.onColor(theme: _theme).computeLuminance(), lessThan(0.2));
      expect(dark.onColor(theme: _theme).computeLuminance(), greaterThan(0.5));
    });

    test('does not special-case the theme accent', () {
      final lightAccent = _theme.copyWith(accent: const Color(0xFFFFEB3B));
      expect(lightAccent.accent.onColor(theme: lightAccent).computeLuminance(), lessThan(0.2));
    });

    test('blends a translucent color onto the surface first', () {
      final lightSurface = _theme.copyWith(surface: Colors.white, onSurface: Colors.black);
      // A 40 % dark green on white is a light tint: dark content. The same color on a dark surface is dark: light content.
      final faded = const Color(0xFF00AA00).disabled;
      expect(faded.onColor(theme: lightSurface).computeLuminance(), lessThan(0.2));
      expect(faded.onColor(theme: _theme).computeLuminance(), greaterThan(0.5));
    });

    testWidgets('keys on a light accent get dark label and icon', (tester) async {
      final lightAccent = _theme.copyWith(accent: const Color(0xFFFFE082));
      await _pump(
        tester,
        GazeKey(content: const GazeKeyIcon(Icons.keyboard_hide), type: GazeKeyType.close, keyboardState: _state()),
        theme: lightAccent,
      );
      expect(tester.widget<Icon>(find.byType(Icon)).color!.computeLuminance(), lessThan(0.2));
    });
  });
}
