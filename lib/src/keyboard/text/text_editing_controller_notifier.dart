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

/// Provides whether [controller] can undo and updates on every change; false without a controller.
class UndoHistoryControllerNotifier extends Notifier<bool> {
  /// Creates the notifier for [controller].
  UndoHistoryControllerNotifier({required this.controller});

  /// The undo history controller observed, if any.
  final UndoHistoryController? controller;

  void _listener() => state = controller?.value.canUndo ?? false;

  @override
  bool build() {
    controller?.addListener(_listener);
    ref.onDispose(() => controller?.removeListener(_listener));
    return controller?.value.canUndo ?? false;
  }
}

/// Provides whether [controller] can redo and updates on every change; false without a controller.
class RedoHistoryControllerNotifier extends Notifier<bool> {
  /// Creates the notifier for [controller].
  RedoHistoryControllerNotifier({required this.controller});

  /// The undo history controller observed, if any.
  final UndoHistoryController? controller;

  void _listener() => state = controller?.value.canRedo ?? false;

  @override
  bool build() {
    controller?.addListener(_listener);
    ref.onDispose(() => controller?.removeListener(_listener));
    return controller?.value.canRedo ?? false;
  }
}
