//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A notifier holding a bool that starts at a given default.
class GazeBoolNotifier extends Notifier<bool> {
  /// Creates a notifier that starts at the given default value.
  // ignore: avoid_positional_boolean_parameters
  GazeBoolNotifier(this._defaultValue);
  final bool _defaultValue;

  @override
  bool build() => _defaultValue;

  /// Sets the state to [value].
  // ignore: use_setters_to_change_properties, avoid_positional_boolean_parameters
  void set(bool value) => state = value;

  /// Flips the state.
  void toggle() => state = !state;
}

/// A notifier holding a value of type [T] that starts at a given default.
class GazeSimpleNotifier<T> extends Notifier<T> {
  /// Creates a notifier that starts at the given default value.
  GazeSimpleNotifier(this._defaultValue);
  final T _defaultValue;

  @override
  T build() => _defaultValue;

  /// Sets the state to [value].
  // ignore: use_setters_to_change_properties
  void set(T value) => state = value;
}
