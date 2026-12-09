//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/gaze_pointer_style.dart';
import 'gaze_settings.dart';
import 'gaze_settings_store.dart';

const _durationKey = 'gazeInteractiveDuration';
const _keyboardDurationKey = 'gazeInteractiveKeyboardDuration';
const _recoverTimeKey = 'gazeInteractiveRecoverTime';
const _scrollFactorKey = 'gazeInteractiveScrollFactor';
const _fixationRadiusKey = 'gazeInteractiveFixationRadius';
const _clickSoundVolumeKey = 'gazeInteractiveClickSoundVolume';
const _clickSoundTypeKey = 'gazeInteractiveClickSoundType';
const _reselectionAccelerationKey = 'gazeInteractiveReselectionAcceleration';
const _keyboardFontSizeKey = 'gazeInteractiveKeyboardFontSize';
const _keyboardIconSizeKey = 'gazeInteractiveKeyboardIconSize';
const _keyboardUtilityFontSizeKey = 'gazeInteractiveKeyboardUtilityFontSize';
const _keyboardUtilityIconSizeKey = 'gazeInteractiveKeyboardUtilityIconSize';
const _pointerColorKey = 'gazeInteractiveGazePointerColorPassive';
const _pointerSizeKey = 'gazeInteractiveGazePointerSize';
const _pointerOpacityKey = 'gazeInteractiveGazePointerOpacity';

/// A [GazeSettingsStore] on [SharedPreferences] that reads and writes the preference keys gaze_interactive has always used.
///
/// The pointer style maps onto the three pointer keys (color as RGB hex, size, opacity); its border width and center dot are not persisted.
/// [save] writes only the keys whose value changed since the last [load] / [save], and [load] never rewrites a stored value. The one write
/// on load is the keyboard dwell migration: while `gazeInteractiveKeyboardDuration` is absent it takes over the stored default dwell and
/// stores it once.
class GazeSharedPreferencesSettingsStore implements GazeSettingsStore {
  /// Creates a store on `prefs`. With [readOnly] the store never writes (secondary engines).
  GazeSharedPreferencesSettingsStore(this._prefs, {this.readOnly = false});

  final SharedPreferences _prefs;

  /// Whether this store never writes the preferences.
  final bool readOnly;

  /// The settings as last loaded or saved: [save] writes the difference to it.
  GazeSettings? _known;

  @override
  GazeSettings load() {
    final settings = _read();
    if (!readOnly && !_prefs.containsKey(_keyboardDurationKey)) unawaited(_prefs.setInt(_keyboardDurationKey, settings.keyboardDuration));
    _known = settings;
    return settings;
  }

  @override
  Future<void> save(GazeSettings settings) async {
    if (readOnly) return;
    final known = _known;
    _known = settings;
    final style = settings.pointerStyle;
    await Future.wait([
      if (known == null || known.duration != settings.duration) _prefs.setInt(_durationKey, settings.duration),
      if (known == null || known.keyboardDuration != settings.keyboardDuration) _prefs.setInt(_keyboardDurationKey, settings.keyboardDuration),
      if (known == null || known.recoverTime != settings.recoverTime) _prefs.setInt(_recoverTimeKey, settings.recoverTime),
      if (known == null || known.scrollFactor != settings.scrollFactor) _prefs.setDouble(_scrollFactorKey, settings.scrollFactor),
      if (known == null || known.fixationRadius != settings.fixationRadius) _prefs.setDouble(_fixationRadiusKey, settings.fixationRadius),
      if (known == null || known.clickSoundVolume != settings.clickSoundVolume) _prefs.setInt(_clickSoundVolumeKey, settings.clickSoundVolume),
      if (known == null || known.clickSoundType != settings.clickSoundType) _prefs.setString(_clickSoundTypeKey, settings.clickSoundType),
      if (known == null || known.reselectionAcceleration != settings.reselectionAcceleration)
        _prefs.setDouble(_reselectionAccelerationKey, settings.reselectionAcceleration),
      if (known == null || known.keyboardFontSize != settings.keyboardFontSize) _prefs.setDouble(_keyboardFontSizeKey, settings.keyboardFontSize),
      if (known == null || known.keyboardIconSize != settings.keyboardIconSize) _prefs.setDouble(_keyboardIconSizeKey, settings.keyboardIconSize),
      if (known == null || known.keyboardUtilityFontSize != settings.keyboardUtilityFontSize)
        _prefs.setDouble(_keyboardUtilityFontSizeKey, settings.keyboardUtilityFontSize),
      if (known == null || known.keyboardUtilityIconSize != settings.keyboardUtilityIconSize)
        _prefs.setDouble(_keyboardUtilityIconSizeKey, settings.keyboardUtilityIconSize),
      if (known == null || known.pointerStyle.color != style.color) _prefs.setString(_pointerColorKey, _colorToHex(style.color.toARGB32())),
      if (known == null || known.pointerStyle.size != style.size) _prefs.setDouble(_pointerSizeKey, style.size),
      if (known == null || known.pointerStyle.opacity != style.opacity) _prefs.setDouble(_pointerOpacityKey, style.opacity),
    ]);
  }

  GazeSettings _read() {
    const defaults = GazeSettings();
    final duration = _int(_durationKey, defaults.duration);
    return GazeSettings(
      duration: duration,
      // Migration: a keyboard dwell that was never stored starts with the stored default dwell, so existing users keep their timing.
      keyboardDuration: _prefs.containsKey(_keyboardDurationKey) ? _int(_keyboardDurationKey, duration) : duration,
      recoverTime: _int(_recoverTimeKey, defaults.recoverTime),
      scrollFactor: _double(_scrollFactorKey, defaults.scrollFactor),
      fixationRadius: _double(_fixationRadiusKey, defaults.fixationRadius),
      clickSoundVolume: _int(_clickSoundVolumeKey, defaults.clickSoundVolume),
      clickSoundType: _string(_clickSoundTypeKey, defaults.clickSoundType),
      reselectionAcceleration: _double(_reselectionAccelerationKey, defaults.reselectionAcceleration),
      keyboardFontSize: _double(_keyboardFontSizeKey, defaults.keyboardFontSize),
      keyboardIconSize: _double(_keyboardIconSizeKey, defaults.keyboardIconSize),
      keyboardUtilityFontSize: _double(_keyboardUtilityFontSizeKey, defaults.keyboardUtilityFontSize),
      keyboardUtilityIconSize: _double(_keyboardUtilityIconSizeKey, defaults.keyboardUtilityIconSize),
      pointerStyle: _readPointerStyle(defaults.pointerStyle),
    );
  }

  GazePointerStyle _readPointerStyle(GazePointerStyle fallback) {
    return fallback.copyWith(
      colorArgb: () => _hexToColor(_prefs.get(_pointerColorKey)) ?? fallback.colorArgb,
      size: _double(_pointerSizeKey, fallback.size),
      opacity: _double(_pointerOpacityKey, fallback.opacity),
    );
  }

  // The reads accept any stored number for int / double, so a value written with the other numeric type is not lost.
  int _int(String key, int fallback) {
    final value = _prefs.get(key);
    return value is num ? value.toInt() : fallback;
  }

  double _double(String key, double fallback) {
    final value = _prefs.get(key);
    return value is num ? value.toDouble() : fallback;
  }

  String _string(String key, String fallback) {
    final value = _prefs.get(key);
    return value is String ? value : fallback;
  }
}

/// `RRGGBB` (upper case) of an ARGB color; the alpha is dropped.
String _colorToHex(int argb) => (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

/// ARGB of a stored `RRGGBB` / `#RRGGBB` / `AARRGGBB` string; null when [value] is not such a string.
int? _hexToColor(Object? value) {
  if (value is! String) return null;
  final hex = value.replaceFirst('#', '');
  final parsed = int.tryParse(hex, radix: 16);
  if (parsed == null) return null;
  return switch (hex.length) {
    6 => 0xFF000000 | parsed,
    8 => parsed,
    _ => null,
  };
}
