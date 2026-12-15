//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/gaze_element_data.dart';
import '../core/gaze_simple_notifiers.dart';

/// The pointer part: the registered pointer views, which of them receives the gaze and draws the snap highlight, and the runtime state of the
/// pointer (whether a sample arrived, its rect, the look of the passive pointer).
class GazePointerRegistry {
  final List<GazePointerData> _views = [];

  /// The rect of the gaze pointer, updated with every sample (drives gaze scrolling).
  final rectProvider = NotifierProvider<GazeSimpleNotifier<Rect>, Rect>(() => GazeSimpleNotifier(Rect.zero));

  /// Optional look of the passive gaze pointer, called with its diameter and color; returning null keeps the built-in filled circle. The pointer
  /// opacity is applied around whatever it returns.
  Widget? Function(BuildContext context, WidgetRef ref, double size, Color color)? passivePointerBuilder;

  /// Whether pointer views draw the pointer (runtime flag, NOT persisted, default true). False hides every pointer view (it stays mounted and
  /// registered), e.g. while the host is operated with an OS pointer instead of the gaze.
  final ValueNotifier<bool> visible = ValueNotifier<bool>(true);

  /// Whether a gaze sample or a dragged pointer position has arrived yet (until then pointer views show the pointer at their center).
  bool get hasGaze => _hasGaze;
  bool _hasGaze = false;

  /// Marks that a gaze sample arrived.
  void markGaze() => _hasGaze = true;

  /// Reports the pointer at [position] with the diameter [size]: marks the gaze and publishes the pointer rect on [rectProvider] (every sample,
  /// gaze scrolling relies on the rect changing).
  void report(WidgetRef ref, Offset position, Size size) {
    _hasGaze = true;
    ref.read(rectProvider.notifier).set(Rect.fromCenter(center: position, width: size.width, height: size.height));
  }

  /// Whether no pointer view is registered.
  bool get isEmpty => _views.isEmpty;

  /// Registers [data]; a second registration with the same key is ignored.
  void register(GazePointerData data) {
    if (_views.any((view) => view.key == data.key)) return;
    _views.add(data);
  }

  /// Removes the view registered under [key].
  void unregister(GlobalKey key) => _views.removeWhere((view) => view.key == key);

  /// The view that receives the gaze: the most recently registered one whose route is still active. A page whose pointer is being popped stays
  /// registered until its exit transition has finished; it is skipped right away, so the pointer below takes over the gaze immediately.
  GazePointerData? get current {
    for (var i = _views.length - 1; i >= 0; i--) {
      if (_views[i].isOnActiveRoute?.call() ?? true) return _views[i];
    }
    return _views.isEmpty ? null : _views.last;
  }

  /// Whether the gaze goes to a custom pointer (a page that registers its own pointer, e.g. a game sprite). The library view then draws only the
  /// snapped box, not a second free ring.
  bool get currentIsCustom {
    final view = current;
    return !(view?.drawsSnapHighlight ?? true) && !(view?.isAppLevel ?? false);
  }

  /// Whether the pointer view [key] draws the snap highlight: an app-level view (outside any route, painted above every page and dialog) if one
  /// draws it, else the most recently registered drawing view whose route is still active. Several views can be mounted at once and the highlight
  /// is global, so only one draws it.
  bool isSnapHighlightOwner(GlobalKey key) {
    for (var i = _views.length - 1; i >= 0; i--) {
      if (_views[i].drawsSnapHighlight && _views[i].isAppLevel) return _views[i].key == key;
    }
    for (var i = _views.length - 1; i >= 0; i--) {
      final view = _views[i];
      if (view.drawsSnapHighlight && (view.isOnActiveRoute?.call() ?? true)) return view.key == key;
    }
    return false;
  }
}
