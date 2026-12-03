//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:enum_to_string/enum_to_string.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStoreNotifier<T> extends Notifier<T> {
  LocalStoreNotifier(this.sharedPreferences, this.sharedPreferencesKey, this.defaultValue, {this.initialValue, this.persist = true});

  final SharedPreferences sharedPreferences;
  final String sharedPreferencesKey;
  final T defaultValue;
  final T? initialValue;

  /// When false this notifier never writes [sharedPreferences] (read-only settings, e.g. for a secondary overlay engine): [update] only sets
  /// the in-memory state.
  final bool persist;

  @override
  T build() {
    final value = initialValue ?? sharedPreferences.get(sharedPreferencesKey) as T? ?? defaultValue;
    // Store the resolved value once when the key is absent (defaults / migrated values). An existing value is never rewritten: a rewrite from a
    // possibly stale prefs cache would clobber changes made by another engine.
    if (persist && !sharedPreferences.containsKey(sharedPreferencesKey)) {
      Future(() async {
        await _store(value);
      });
    }
    return value;
  }

  Future<void> update(T value) async {
    if (persist) await _store(value);
    state = value;
  }

  Future<void> _store(T value) async {
    if (value is String) {
      await sharedPreferences.setString(sharedPreferencesKey, value);
    } else if (value is bool) {
      await sharedPreferences.setBool(sharedPreferencesKey, value);
    } else if (value is int) {
      await sharedPreferences.setInt(sharedPreferencesKey, value);
    } else if (value is double) {
      await sharedPreferences.setDouble(sharedPreferencesKey, value);
    } else if (value is List<String>) {
      await sharedPreferences.setStringList(sharedPreferencesKey, value);
    } else if (value is Enum) {
      await sharedPreferences.setString(sharedPreferencesKey, EnumToString.convertToString(value));
    } else if (value is List<Enum>) {
      await sharedPreferences.setStringList(sharedPreferencesKey, value.map(EnumToString.convertToString).toList());
    }
  }

  T get getState => state;
}
