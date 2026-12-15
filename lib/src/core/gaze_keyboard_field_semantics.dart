//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';

/// The runtime switch of the semantics of the keyboard's text field: whether the field is reported to the platform accessibility. Not
/// persisted; the keyboard text widget listens to [listenable].
class GazeKeyboardFieldSemantics {
  final ValueNotifier<bool> _enabled = ValueNotifier<bool>(true);

  /// Whether the keyboard's text field is reported to the platform accessibility (default true).
  bool get enabled => _enabled.value;
  set enabled(bool value) => _enabled.value = value;

  /// Notifies when [enabled] changes.
  ValueListenable<bool> get listenable => _enabled;
}
