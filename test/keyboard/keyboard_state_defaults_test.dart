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
import 'package:gaze_interactive/src/widgets/keyboard/keyboard_mail_completions.dart';

GazeKeyboardState _state({List<String>? mailCompletions, Language? language, KeyboardPlatformType? platform}) => GazeKeyboardState(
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
      expect(Language.fromLocale(const Locale('de', 'AT')), Language.german);
      expect(Language.fromLocale(const Locale('en', 'US')), Language.english);
      expect(Language.fromLocale(const Locale('fr')), Language.english);
      expect(_state(language: Language.german).language, Language.german);
      expect(_state().language, Language.system);
    });

    test('the platform type follows the target platform unless the host passes one', () {
      for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(_state().keyboardPlatformType, KeyboardPlatformType.mobile);
      }
      for (final platform in [TargetPlatform.macOS, TargetPlatform.windows, TargetPlatform.linux]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(_state().keyboardPlatformType, KeyboardPlatformType.desktop);
      }
      expect(_state(platform: KeyboardPlatformType.mobile).keyboardPlatformType, KeyboardPlatformType.mobile);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  testWidgets('the mail completions row shows the completions of the state', (tester) async {
    final state = GazeKeyboardState(
      controller: TextEditingController(),
      route: 'test',
      type: KeyboardType.email,
      selectedKeyboardPlatformType: KeyboardPlatformType.desktop,
      mailCompletions: const ['@example.org', '@example.net'],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: InMemoryGazeSettingsStore()))],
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
