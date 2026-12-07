//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the current text of [controller] and updates on every change.
class TextEditingControllerTextNotifier extends Notifier<String> {
  /// Creates the notifier for [controller].
  TextEditingControllerTextNotifier({required this.controller});

  /// The controller whose text is published.
  final TextEditingController controller;

  void _listener() => state = controller.text;

  @override
  String build() {
    controller.addListener(_listener);
    ref.onDispose(() => controller.removeListener(_listener));
    return controller.text;
  }
}

/// Provides whether [controller] can undo and updates on every change.
class UndoHistoryControllerNotifier extends Notifier<bool> {
  /// Creates the notifier for [controller].
  UndoHistoryControllerNotifier({required this.controller});

  /// The undo history controller observed.
  final UndoHistoryController controller;

  void _listener() => state = controller.value.canUndo;

  @override
  bool build() {
    controller.addListener(_listener);
    ref.onDispose(() => controller.removeListener(_listener));
    return controller.value.canUndo;
  }
}

/// Provides whether [controller] can redo and updates on every change.
class RedoHistoryControllerNotifier extends Notifier<bool> {
  /// Creates the notifier for [controller].
  RedoHistoryControllerNotifier({required this.controller});

  /// The undo history controller observed.
  final UndoHistoryController controller;

  void _listener() => state = controller.value.canRedo;

  @override
  bool build() {
    controller.addListener(_listener);
    ref.onDispose(() => controller.removeListener(_listener));
    return controller.value.canRedo;
  }
}
