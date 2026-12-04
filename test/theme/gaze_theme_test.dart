//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';

const _custom = GazeTheme(
  accent: Color(0xFF111111),
  onAccent: Color(0xFF222222),
  surface: Color(0xFF333333),
  onSurface: Color(0xFF444444),
  disabledContent: Color(0xFF555555),
  panel: Color(0xFF666666),
  destructive: Color(0xFF777777),
  onDestructive: Color(0xFF888888),
  disabledButton: Color(0xFF999999),
  scrollIndicator: Color(0xFFAAAAAA),
  scrollIndicatorIcon: Color(0xFFBBBBBB),
  scrollIndicatorActiveIcon: Color(0xFFCCCCCC),
);

Future<void> _pumpCopyButton(WidgetTester tester, {ThemeData? theme}) async {
  final state = GazeKeyboardState(controller: TextEditingController(), route: 'test', selectedKeyboardPlatformType: KeyboardPlatformType.desktop);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: InMemoryGazeSettingsStore()))],
      child: MaterialApp(
        theme: theme,
        home: Scaffold(
          body: SizedBox(
            width: 100,
            height: 100,
            child: CopyButton(state: state, node: FocusNode()),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('GazeTheme', () {
    test('derives neutral colors from a color scheme', () {
      const scheme = ColorScheme.dark();
      final theme = GazeTheme.fromColorScheme(scheme);
      expect(theme.accent, scheme.primary);
      expect(theme.onAccent, scheme.onPrimary);
      expect(theme.surface, scheme.surface);
      expect(theme.onSurface, scheme.onSurface);
      expect(theme.destructive, scheme.error);
      expect(theme.onDestructive, scheme.onError);
    });

    testWidgets('of() falls back to the colors of the ambient color scheme', (tester) async {
      late GazeTheme found;
      final data = ThemeData(colorScheme: const ColorScheme.light(primary: Colors.teal));
      await tester.pumpWidget(
        MaterialApp(
          theme: data,
          home: Builder(
            builder: (context) {
              found = GazeTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(found.accent, Colors.teal);
      expect(found.surface, data.colorScheme.surface);
    });

    testWidgets('of() returns the registered extension', (tester) async {
      late GazeTheme found;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: const [_custom]),
          home: Builder(
            builder: (context) {
              found = GazeTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(found, same(_custom));
    });

    test('copyWith replaces only the given colors', () {
      final copy = _custom.copyWith(accent: Colors.red);
      expect(copy.accent, Colors.red);
      expect(copy.surface, _custom.surface);
      expect(copy.scrollIndicatorActiveIcon, _custom.scrollIndicatorActiveIcon);
    });

    test('lerp blends two themes', () {
      final other = _custom.copyWith(accent: const Color(0xFF333333));
      expect(_custom.lerp(other, 1).accent, const Color(0xFF333333));
      expect(_custom.lerp(other, 0).accent, _custom.accent);
      expect(_custom.lerp(null, 0.5), same(_custom));
    });

    testWidgets('a keyboard utility button takes its disabled content color from the registered theme', (tester) async {
      await _pumpCopyButton(tester, theme: ThemeData(extensions: const [_custom]));
      expect(tester.widget<Icon>(find.byIcon(Icons.copy)).color, _custom.disabledContent);
    });

    testWidgets('a keyboard utility button uses the derived neutral colors without an extension', (tester) async {
      final theme = ThemeData.dark();
      await _pumpCopyButton(tester, theme: theme);
      expect(tester.widget<Icon>(find.byIcon(Icons.copy)).color, GazeTheme.fromColorScheme(theme.colorScheme).disabledContent);
    });
  });
}
