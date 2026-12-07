//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A size the keyboard actually renders with (runtime, not persisted), published after layout so other widgets can match the keyboard.
class GazeKeyboardComputedSizeNotifier extends Notifier<double> {
  /// Creates the notifier with the design baseline [_initial] as its value until the keyboard has laid out.
  GazeKeyboardComputedSizeNotifier(this._initial);

  final double _initial;
  double? _pending;

  @override
  double build() => _initial;

  /// Publishes [size] after the current frame: the keys resolve it inside their LayoutBuilder, where providers must not change. Every key of a
  /// build resolves the same size, so only the first call per value schedules the update.
  void publish(double size) {
    if (size == state || size == _pending) return;
    _pending = size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pending = null;
      if (ref.mounted) state = size;
    });
  }
}
