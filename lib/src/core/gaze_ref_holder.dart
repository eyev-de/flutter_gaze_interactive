//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the `WidgetRef` of the `GazeContext` that is currently mounted, so state outside the widget tree can read providers.
class GazeRefHolder {
  WidgetRef Function()? _getter;

  /// Whether a `GazeContext` is bound.
  bool get isBound => _getter != null;

  /// The bound ref; throws a [StateError] before a `GazeContext` was built.
  WidgetRef get ref {
    final getter = _getter;
    if (getter == null) throw StateError('GazeInteractiveState.ref accessed before GazeContext was built');
    return getter();
  }

  /// Binds [getter], which returns the ref of the mounted `GazeContext`.
  // ignore: use_setters_to_change_properties
  void bind(WidgetRef Function() getter) => _getter = getter;

  /// Drops the binding.
  void unbind() => _getter = null;
}
