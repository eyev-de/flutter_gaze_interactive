//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'gaze_settings.dart';

/// Where the [GazeSettings] of a `GazeInteractiveState` come from and go to.
abstract interface class GazeSettingsStore {
  /// The stored settings; a missing value is its default. Synchronous and free of side effects on stored values the user set.
  GazeSettings load();

  /// Persists [settings]. Stores that are read-only ignore it.
  Future<void> save(GazeSettings settings);
}
