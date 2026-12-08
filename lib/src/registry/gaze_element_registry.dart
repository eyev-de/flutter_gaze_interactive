//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:collection';

import 'package:flutter/widgets.dart';

import '../core/extensions.dart';
import '../core/gaze_element_data.dart';

/// The registered gaze elements (everything except pointer views) and their cached paint bounds.
class GazeElementRegistry {
  final List<GazeElementData> _elements = [];

  /// Read-only view of the registered elements in registration order.
  late final List<GazeElementData> elements = UnmodifiableListView(_elements);

  /// Number of registered elements.
  int get length => _elements.length;

  /// Whether [element] is registered.
  bool contains(GazeElementData element) => _elements.contains(element);

  /// Registers [data]; a second registration with the same key is ignored.
  void register(GazeElementData data) {
    if (_elements.any((element) => element.key == data.key)) return;
    _elements.add(data);
  }

  /// Removes the element registered under [key].
  void unregister(GlobalKey key) => _elements.removeWhere((element) => element.key == key);

  /// Drops every cached bounds, so the next read measures the element live from the render tree.
  void invalidateBounds() {
    for (final element in _elements) {
      element.cachedBounds = null;
    }
  }

  /// Re-measures the elements accepted by [include] from the render tree; an element that cannot be measured keeps its previous bounds.
  void refreshBounds({required bool Function(String? itemRoute) include}) {
    for (final element in _elements) {
      if (!include(element.route)) continue;
      element.cachedBounds = element.key.globalPaintBounds ?? element.cachedBounds;
    }
  }
}
