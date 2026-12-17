//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/core/system_locale.dart';
import 'package:gaze_interactive/src/services/audioplayers_gaze_sound_player.dart';
import 'package:gaze_interactive/src/services/speech_to_text_gaze_speech_input.dart';

class _FakeSoundPlayer implements GazeSoundPlayer {
  final clicks = <(GazeClickSoundType, GazeClickSoundVolume)>[];

  @override
  Future<void> playClick({required GazeClickSoundType type, required GazeClickSoundVolume volume}) async => clicks.add((type, volume));
}

class _FakeSpeechInput implements GazeSpeechInput {
  @override
  Future<bool> initialize({required String localeId}) async => true;

  @override
  Future<List<GazeSpeechLocale>> locales() async => const [];

  @override
  Future<bool> hasPermission() async => true;

  @override
  bool get isListening => false;

  @override
  Stream<String> listen({required String localeId}) => const Stream.empty();

  @override
  Future<void> stop() async {}
}

GazeInteractiveState _state({GazeSoundPlayer? soundPlayer, GazeSpeechInput? speechInput, GazeSettings settings = const GazeSettings()}) {
  return GazeInteractiveState(settingsStore: GazeInMemorySettingsStore(settings), soundPlayer: soundPlayer, speechInput: speechInput);
}

void main() {
  group('click sound', () {
    test('plays the configured type and volume through the injected player', () async {
      final player = _FakeSoundPlayer();
      final state = _state(
        soundPlayer: player,
        settings: const GazeSettings(clickSoundType: 'Laptop Keyboard', clickSoundVolume: 7),
      );
      await state.playClickSound();
      expect(player.clicks, [(GazeClickSoundType.laptopKeyboard, GazeClickSoundVolume.val7)]);
    });

    test('defaultVolume plays the default volume instead of the configured one', () async {
      final player = _FakeSoundPlayer();
      final state = _state(soundPlayer: player, settings: const GazeSettings(clickSoundVolume: 10));
      await state.playClickSound(defaultVolume: true);
      expect(player.clicks.single.$2, GazeClickSoundVolume.getDefault());
    });

    test('an unsupported configured volume fails the returned future, never the caller', () async {
      final state = _state(soundPlayer: _FakeSoundPlayer(), settings: const GazeSettings(clickSoundVolume: 4));
      await expectLater(state.playClickSound(), throwsException);
    });
  });

  group('defaults and injection', () {
    test('the state exposes the injected services', () {
      final player = _FakeSoundPlayer();
      final speech = _FakeSpeechInput();
      final state = _state(soundPlayer: player, speechInput: speech);
      expect(state.soundPlayer, same(player));
      expect(state.speechInput, same(speech));
    });

    test('the defaults are the plugin adapters', () {
      final state = _state();
      expect(state.soundPlayer, isA<AudioplayersGazeSoundPlayer>());
      expect(state.speechInput, isA<SpeechToTextGazeSpeechInput>());
    });

    test('constructing the state has no global side effect on the audio cache', () {
      AudioCache.instance.prefix = 'assets/';
      _state();
      expect(AudioCache.instance.prefix, 'assets/');
    });
  });

  group('GazeSpeechLocale', () {
    test('language is the first word of the name', () {
      expect(const GazeSpeechLocale(localeId: 'de-DE', name: 'German (Germany)').language, 'German');
      expect(const GazeSpeechLocale(localeId: 'x', name: '').language, '');
    });

    test('systemLocale finds the locale of the operating system', () {
      final system = systemLocaleId();
      final locales = [const GazeSpeechLocale(localeId: 'zz-ZZ', name: 'Other'), GazeSpeechLocale(localeId: system, name: 'System')];
      expect(locales.systemLocale?.name, 'System');
      expect(const <GazeSpeechLocale>[].systemLocale, isNull);
    });

    test('matchesId ignores the _ or - separator', () {
      const locale = GazeSpeechLocale(localeId: 'de_DE', name: 'German (Germany)');
      expect(locale.matchesId('de-DE'), isTrue);
      expect(locale.matchesId('de_DE'), isTrue);
      expect(locale.matchesId('de-AT'), isFalse);
    });

    test('systemLocale finds an underscore id of the operating system', () {
      final underscore = systemLocaleId().replaceAll('-', '_');
      final locales = [const GazeSpeechLocale(localeId: 'zz_ZZ', name: 'Other'), GazeSpeechLocale(localeId: underscore, name: 'System')];
      expect(locales.systemLocale?.name, 'System');
    });
  });
}
