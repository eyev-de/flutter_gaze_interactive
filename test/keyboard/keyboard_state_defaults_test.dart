//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/keyboard/page/keyboard_mail_completions.dart';

GazeKeyboardState _state({List<String>? mailCompletions, GazeKeyboardLanguage? language, GazeKeyboardPlatformType? platform}) => GazeKeyboardState(
  controller: TextEditingController(),
  route: 'test',
  language: language,
  selectedKeyboardPlatformType: platform,
  mailCompletions: mailCompletions ?? GazeKeyboardState.defaultMailCompletions,
);

void main() {
  group('GazeKeyboardState defaults', () {
    test('the default mail completions are neutral', () {
      expect(GazeKeyboardState.defaultMailCompletions, isNotEmpty);
      expect(GazeKeyboardState.defaultMailCompletions.any((c) => c.contains('eyev')), isFalse);
      expect(_state().mailCompletions, GazeKeyboardState.defaultMailCompletions);
      expect(_state(mailCompletions: const ['@example.org']).mailCompletions, ['@example.org']);
    });

    test('the language is German for German locales and English otherwise', () {
      expect(GazeKeyboardLanguage.fromLocale(const Locale('de', 'AT')), GazeKeyboardLanguage.german);
      expect(GazeKeyboardLanguage.fromLocale(const Locale('en', 'US')), GazeKeyboardLanguage.english);
      expect(GazeKeyboardLanguage.fromLocale(const Locale('fr')), GazeKeyboardLanguage.english);
      expect(_state(language: GazeKeyboardLanguage.german).language, GazeKeyboardLanguage.german);
      expect(_state().language, GazeKeyboardLanguage.system);
    });

    test('the platform type follows the target platform unless the host passes one', () {
      for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(_state().keyboardPlatformType, GazeKeyboardPlatformType.mobile);
      }
      for (final platform in [TargetPlatform.macOS, TargetPlatform.windows, TargetPlatform.linux]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(_state().keyboardPlatformType, GazeKeyboardPlatformType.desktop);
      }
      expect(_state(platform: GazeKeyboardPlatformType.mobile).keyboardPlatformType, GazeKeyboardPlatformType.mobile);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  testWidgets('the mail completions row shows the completions of the state', (tester) async {
    final state = GazeKeyboardState(
      controller: TextEditingController(),
      route: 'test',
      type: GazeKeyboardType.email,
      selectedKeyboardPlatformType: GazeKeyboardPlatformType.desktop,
      mailCompletions: const ['@example.org', '@example.net'],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: GazeInMemorySettingsStore()))],
        child: MaterialApp(
          home: Scaffold(
            body: KeyboardMailCompletions(state: state, node: FocusNode()),
          ),
        ),
      ),
    );
    expect(find.text('@example.org'), findsOneWidget);
    expect(find.text('@example.net'), findsOneWidget);
  });
}
