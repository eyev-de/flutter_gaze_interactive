//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';

/// The runtime switch of the scroll semantics of the scroll views inside a `GazeScrollable`: whether they keep their platform scroll semantics
/// (implicit scrolling). Not persisted; `GazeScrollableImpl` listens to [listenable].
class GazeScrollSemantics {
  final ValueNotifier<bool> _enabled = ValueNotifier<bool>(true);

  /// Whether the scroll views keep their platform scroll semantics (default true).
  bool get enabled => _enabled.value;
  set enabled(bool value) => _enabled.value = value;

  /// Notifies when [enabled] changes.
  ValueListenable<bool> get listenable => _enabled;
}
