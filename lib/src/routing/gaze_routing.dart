//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/gaze_ref_holder.dart';
import '../core/gaze_simple_notifiers.dart';

/// The current route and the active flag of the gaze layer, plus the rule that decides which elements belong to the current route.
class GazeRouting {
  /// Creates the routing state; the providers are read through [_refs].
  GazeRouting(this._refs);

  final GazeRefHolder _refs;

  /// Whether gaze is processed at all.
  final activeProvider = NotifierProvider<GazeBoolNotifier, bool>(() => GazeBoolNotifier(true));

  /// The route whose elements react to the gaze.
  final currentRouteProvider = NotifierProvider<GazeSimpleNotifier<String>, String>(() => GazeSimpleNotifier(''));

  /// Route-only pre-filter that decides whether an element of `itemRoute` belongs to `currentRoute`. Null = an element belongs when its route
  /// is null or equal to the current one.
  bool Function(String? itemRoute, String currentRoute)? routeFilter;

  /// The current route; setting it is applied in a microtask (safe to assign during a build).
  String get currentRoute => _refs.ref.read(currentRouteProvider);

  set currentRoute(String value) {
    if (_refs.ref.read(currentRouteProvider) == value) return;
    scheduleMicrotask(() => _refs.ref.read(currentRouteProvider.notifier).set(value));
  }

  /// Whether gaze is processed; setting it is applied in a microtask, so code that reads it right after an await sees the new value.
  bool get active => _refs.ref.read(activeProvider);

  set active(bool value) {
    if (_refs.ref.read(activeProvider) == value) return;
    scheduleMicrotask(() => _refs.ref.read(activeProvider.notifier).set(value));
  }

  /// Whether an element of `itemRoute` belongs to [currentRoute].
  bool allows(String? itemRoute, String currentRoute) {
    final filter = routeFilter;
    return filter != null ? filter(itemRoute, currentRoute) : itemRoute == null || itemRoute == currentRoute;
  }
}
