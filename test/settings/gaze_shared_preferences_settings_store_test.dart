//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _allKeys = {
  'gazeInteractiveDuration': 700,
  'gazeInteractiveKeyboardDuration': 400,
  'gazeInteractiveRecoverTime': 2000,
  'gazeInteractiveScrollFactor': 60.0,
  'gazeInteractiveFixationRadius': 90.0,
  'gazeInteractiveClickSoundVolume': 3,
  'gazeInteractiveClickSoundType': 'Tick',
  'gazeInteractiveReselectionAcceleration': 0.5,
  'gazeInteractiveKeyboardFontSize': 24.0,
  'gazeInteractiveKeyboardIconSize': 30.0,
  'gazeInteractiveKeyboardUtilityFontSize': 14.0,
  'gazeInteractiveKeyboardUtilityIconSize': 18.0,
  'gazeInteractiveGazePointerColorPassive': '00BCD4',
  'gazeInteractiveGazePointerSize': 40.0,
  'gazeInteractiveGazePointerOpacity': 0.8,
};

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  group('GazeSharedPreferencesSettingsStore load', () {
    test('empty prefs give the default settings', () async {
      final store = GazeSharedPreferencesSettingsStore(await _prefs());
      expect(store.load(), const GazeSettings());
    });

    test('reads every existing key', () async {
      final settings = GazeSharedPreferencesSettingsStore(await _prefs(_allKeys)).load();
      expect(settings.duration, 700);
      expect(settings.keyboardDuration, 400);
      expect(settings.recoverTime, 2000);
      expect(settings.scrollFactor, 60.0);
      expect(settings.fixationRadius, 90.0);
      expect(settings.clickSoundVolume, 3);
      expect(settings.clickSoundType, 'Tick');
      expect(settings.reselectionAcceleration, 0.5);
      expect(settings.keyboardFontSize, 24.0);
      expect(settings.keyboardIconSize, 30.0);
      expect(settings.keyboardUtilityFontSize, 14.0);
      expect(settings.keyboardUtilityIconSize, 18.0);
      expect(settings.pointerStyle.colorArgb, 0xFF00BCD4);
      expect(settings.pointerStyle.size, 40.0);
      expect(settings.pointerStyle.opacity, 0.8);
      expect(settings.pointerStyle.borderWidth, const GazePointerStyle().borderWidth);
    });

    test('a number stored with the other numeric type is read', () async {
      final settings = GazeSharedPreferencesSettingsStore(await _prefs({'gazeInteractiveGazePointerSize': 40, 'gazeInteractiveRecoverTime': 2000.0})).load();
      expect(settings.pointerStyle.size, 40.0);
      expect(settings.recoverTime, 2000);
    });

    test('an invalid stored color falls back to the default color', () async {
      final settings = GazeSharedPreferencesSettingsStore(await _prefs({'gazeInteractiveGazePointerColorPassive': 'nope'})).load();
      expect(settings.pointerStyle.colorArgb, GazeSettings.defaultPointerStyle.colorArgb);
    });

    test('keyboard dwell migration: key absent takes over the stored duration and stores it once', () async {
      final prefs = await _prefs({'gazeInteractiveDuration': 650});
      final settings = GazeSharedPreferencesSettingsStore(prefs).load();
      expect(settings.keyboardDuration, 650);
      expect(prefs.getInt('gazeInteractiveKeyboardDuration'), 650);
    });

    test('keyboard dwell migration: both absent gives the default', () async {
      final settings = GazeSharedPreferencesSettingsStore(await _prefs()).load();
      expect(settings.keyboardDuration, gazeInteractiveDefaultDuration);
    });

    test('keyboard dwell: a stored value wins over the duration', () async {
      final settings = GazeSharedPreferencesSettingsStore(await _prefs({'gazeInteractiveDuration': 650, 'gazeInteractiveKeyboardDuration': 300})).load();
      expect(settings.keyboardDuration, 300);
    });

    test('load stores nothing else and rewrites no existing key', () async {
      final prefs = await _prefs({'gazeInteractiveDuration': 650});
      GazeSharedPreferencesSettingsStore(prefs).load();
      expect(prefs.getKeys(), {'gazeInteractiveDuration', 'gazeInteractiveKeyboardDuration'});
      // Another engine changes a value afterwards; a later load must not write it back.
      await prefs.setInt('gazeInteractiveDuration', 999);
      GazeSharedPreferencesSettingsStore(prefs).load();
      expect(prefs.getInt('gazeInteractiveDuration'), 999);
    });
  });

  group('GazeSharedPreferencesSettingsStore save', () {
    test('round trip writes the existing keys', () async {
      final prefs = await _prefs();
      final store = GazeSharedPreferencesSettingsStore(prefs)..load();
      const settings = GazeSettings(
        duration: 700,
        keyboardDuration: 400,
        recoverTime: 2000,
        scrollFactor: 60,
        fixationRadius: 90,
        clickSoundVolume: 3,
        clickSoundType: 'Tick',
        reselectionAcceleration: 0.5,
        keyboardFontSize: 24,
        keyboardIconSize: 30,
        keyboardUtilityFontSize: 14,
        keyboardUtilityIconSize: 18,
        pointerStyle: GazePointerStyle(colorArgb: 0xFF00BCD4, size: 40, opacity: 0.8),
      );
      await store.save(settings);
      for (final entry in _allKeys.entries) {
        expect(prefs.get(entry.key), entry.value, reason: entry.key);
      }
      expect(GazeSharedPreferencesSettingsStore(prefs).load(), settings);
    });

    test('writes only what changed since the load', () async {
      final prefs = await _prefs({'gazeInteractiveDuration': 650, 'gazeInteractiveKeyboardDuration': 300});
      final store = GazeSharedPreferencesSettingsStore(prefs);
      final loaded = store.load();
      // Another engine changes a value behind this store's back; saving an unrelated field must not clobber it.
      await prefs.setInt('gazeInteractiveDuration', 999);
      await store.save(loaded.copyWith(recoverTime: 2000));
      expect(prefs.getInt('gazeInteractiveDuration'), 999);
      expect(prefs.getInt('gazeInteractiveRecoverTime'), 2000);
      expect(prefs.containsKey('gazeInteractiveGazePointerSize'), isFalse);
    });

    test('a pointer color is stored as RGB hex', () async {
      final prefs = await _prefs();
      final store = GazeSharedPreferencesSettingsStore(prefs)..load();
      await store.save(const GazeSettings(pointerStyle: GazePointerStyle(colorArgb: 0x80123456)));
      expect(prefs.getString('gazeInteractiveGazePointerColorPassive'), '123456');
    });

    test('readOnly never writes, neither on load nor on save', () async {
      final prefs = await _prefs({'gazeInteractiveDuration': 650});
      final store = GazeSharedPreferencesSettingsStore(prefs, readOnly: true);
      final loaded = store.load();
      expect(loaded.keyboardDuration, 650);
      await store.save(loaded.copyWith(duration: 111, keyboardDuration: 222, pointerStyle: const GazePointerStyle(size: 30)));
      expect(prefs.getKeys(), {'gazeInteractiveDuration'});
      expect(prefs.getInt('gazeInteractiveDuration'), 650);
    });
  });

  group('GazeInteractiveState with the store', () {
    test('settings are loaded at construction and changes are saved to the store', () async {
      final prefs = await _prefs({'gazeInteractiveDuration': 650, 'gazeInteractiveKeyboardDuration': 300});
      final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(prefs));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(state.settings).duration, 650);
      await state.editSettings((s) => s.copyWith(duration: 800));
      expect(prefs.getInt('gazeInteractiveDuration'), 800);
      expect(container.read(state.settings).duration, 800);
    });

    test('a read-only state changes settings in memory only', () async {
      final prefs = await _prefs({'gazeInteractiveDuration': 650});
      final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(prefs, readOnly: true));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await state.editSettings((s) => s.copyWith(duration: 800));
      await state.editSettings((s) => s.copyWith(pointerStyle: const GazePointerStyle(size: 30)), persist: false);
      expect(container.read(state.settings).duration, 800);
      expect(container.read(state.pointerStyleSetting).size, 30);
      expect(prefs.getKeys(), {'gazeInteractiveDuration'});
      expect(prefs.getInt('gazeInteractiveDuration'), 650);
    });
  });
}
