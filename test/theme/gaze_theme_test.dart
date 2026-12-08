//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/theme/gaze_color_contrast.dart';

const _custom = GazeTheme(
  accent: Color(0xFF111111),
  surface: Color(0xFF333333),
  onSurface: Color(0xFF444444),
  disabledContent: Color(0xFF555555),
  panel: Color(0xFF666666),
  destructive: Color(0xFF777777),
  disabledButton: Color(0xFF999999),
  scrollIndicator: Color(0xFFAAAAAA),
  scrollIndicatorIcon: Color(0xFFBBBBBB),
  scrollIndicatorActiveIcon: Color(0xFFCCCCCC),
);

Future<void> _pumpCopyButton(WidgetTester tester, {ThemeData? theme}) async {
  final state = GazeKeyboardState(controller: TextEditingController(), route: 'test', selectedKeyboardPlatformType: GazeKeyboardPlatformType.desktop);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: GazeInMemorySettingsStore()))],
      child: MaterialApp(
        theme: theme,
        home: Scaffold(
          body: SizedBox(
            width: 100,
            height: 100,
            child: GazeKeyboardCopyButton(state: state, node: FocusNode()),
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
      expect(theme.surface, scheme.surface);
      expect(theme.onSurface, scheme.onSurface);
      expect(theme.destructive, scheme.error);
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

    group('contentOn', () {
      test('is dark on a light background and light on a dark background', () {
        expect(_custom.contentOn(const Color(0xFFFFE082)).computeLuminance(), lessThan(0.2));
        expect(_custom.contentOn(const Color(0xFF1B5E20)).computeLuminance(), greaterThan(0.5));
      });

      test('blends a translucent background over the surface first', () {
        const translucent = Color(0x6600AA00);
        final lightSurface = _custom.copyWith(surface: Colors.white, onSurface: Colors.black);
        final darkSurface = _custom.copyWith(surface: Colors.black, onSurface: Colors.white);
        expect(lightSurface.contentOn(translucent).computeLuminance(), lessThan(0.2));
        expect(darkSurface.contentOn(translucent).computeLuminance(), greaterThan(0.5));
      });

      test('equals the content color the keyboard picks (onColor)', () {
        for (final color in const [Color(0xFFFFE082), Color(0xFF1B5E20), Color(0x6600AA00), Color(0xFF777777)]) {
          expect(_custom.contentOn(color), color.onColor(theme: _custom));
        }
      });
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
