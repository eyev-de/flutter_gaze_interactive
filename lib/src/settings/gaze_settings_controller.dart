//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';

import 'gaze_settings.dart';
import 'gaze_settings_store.dart';

/// Holds the current [GazeSettings] and persists changes through a [GazeSettingsStore].
///
/// Needs no widget tree, so settings can be applied before the first frame. Notifies on every change of the value.
class GazeSettingsController extends ValueNotifier<GazeSettings> {
  /// Creates a controller that starts with `store.load()`.
  GazeSettingsController(GazeSettingsStore store) : this._(store, store.load());

  GazeSettingsController._(this._store, GazeSettings initial) : _persisted = initial, super(initial);

  final GazeSettingsStore _store;

  /// What the store holds: the settings of the last persisted change.
  GazeSettings _persisted;

  /// Replaces the settings. With [persist] false they only change in memory (e.g. a style pushed by a host that stores it elsewhere).
  ///
  /// A persisted change that does not itself change the pointer style keeps the style the store already holds, so an in-memory style is
  /// never written as a side effect of another setting.
  Future<void> update(GazeSettings settings, {bool persist = true}) {
    final previous = value;
    value = settings;
    if (!persist) return Future<void>.value();
    final toSave = settings.pointerStyle == previous.pointerStyle ? settings.copyWith(pointerStyle: _persisted.pointerStyle) : settings;
    _persisted = toSave;
    return _store.save(toSave);
  }

  /// [update] with the result of [change] applied to the current settings.
  Future<void> edit(GazeSettings Function(GazeSettings current) change, {bool persist = true}) => update(change(value), persist: persist);
}
