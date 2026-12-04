//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'gaze_settings.dart';
import 'gaze_settings_store.dart';

/// A [GazeSettingsStore] that only keeps the settings in memory (tests, examples).
class InMemoryGazeSettingsStore implements GazeSettingsStore {
  /// Creates a store that starts with [initial] (default: the default settings).
  InMemoryGazeSettingsStore([GazeSettings initial = const GazeSettings()]) : _settings = initial;

  GazeSettings _settings;

  /// How often [save] was called.
  int saveCount = 0;

  @override
  GazeSettings load() => _settings;

  @override
  Future<void> save(GazeSettings settings) async {
    saveCount++;
    _settings = settings;
  }
}
