//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'gaze_settings.dart';
import 'gaze_settings_controller.dart';

/// Riverpod view of a [GazeSettingsController]: its state follows the controller, its methods change it.
class GazeSettingsNotifier extends Notifier<GazeSettings> {
  /// Creates a notifier on [_controller].
  GazeSettingsNotifier(this._controller);

  final GazeSettingsController _controller;

  @override
  GazeSettings build() {
    void follow() => state = _controller.value;
    _controller.addListener(follow);
    ref.onDispose(() => _controller.removeListener(follow));
    return _controller.value;
  }

  /// See [GazeSettingsController.update].
  Future<void> update(GazeSettings settings, {bool persist = true}) => _controller.update(settings, persist: persist);

  /// See [GazeSettingsController.edit].
  Future<void> edit(GazeSettings Function(GazeSettings current) change, {bool persist = true}) => _controller.edit(change, persist: persist);
}
