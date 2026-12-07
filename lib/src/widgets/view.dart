//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/element_data.dart';
import '../core/element_type.dart';
import '../core/extensions.dart';
import '../core/scroll_direction.dart';
import '../gaze_interactive_provider.dart';
import '../gaze_interactive_state.dart';

/// Reports the gaze entering and leaving its [child] and turns gaze at the edges of the child into scroll commands.
class GazeView extends StatefulWidget {
  /// Creates a gaze view on [route].
  const GazeView({
    super.key,
    required this.child,
    required this.route,
    this.onGazeEnter,
    this.onGazeLeave,
    this.onGaze,
    this.onScroll,
    this.scrollAreaLeft = 0.3,
    this.scrollAreaRight = 0.3,
    this.scrollAreaTop = 0.3,
    this.scrollAreaBottom = 0.3,
  });

  /// The widget whose gaze is observed.
  final Widget child;

  /// The route the view belongs to.
  final String route;

  /// Called when the gaze enters the view.
  final void Function()? onGazeEnter;

  /// Called when the gaze leaves the view.
  final void Function()? onGazeLeave;

  /// Called with the gaze position while it is inside the view.
  final void Function(Offset)? onGaze;

  /// Called with the direction and a speed factor while the gaze is in a scroll area at an edge of the view; the factor grows towards the edge.
  final void Function(GazeScrollDirection, double)? onScroll;

  /// Width of the left scroll area as a fraction of the view's width.
  final double scrollAreaLeft;

  /// Width of the right scroll area as a fraction of the view's width.
  final double scrollAreaRight;

  /// Height of the top scroll area as a fraction of the view's height.
  final double scrollAreaTop;

  /// Height of the bottom scroll area as a fraction of the view's height.
  final double scrollAreaBottom;

  @override
  State<GazeView> createState() => _GazeViewState();
}

class _GazeViewState extends State<GazeView> {
  // Stable across rebuilds: the key is the identity of the registered element.
  final GlobalKey _key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return GazeViewImpl(
      wrappedKey: _key,
      route: widget.route,
      onGazeEnter: widget.onGazeEnter,
      onGazeLeave: widget.onGazeLeave,
      onGaze: widget.onGaze,
      onScroll: widget.onScroll,
      scrollAreaLeft: widget.scrollAreaLeft,
      scrollAreaRight: widget.scrollAreaRight,
      scrollAreaTop: widget.scrollAreaTop,
      scrollAreaBottom: widget.scrollAreaBottom,
      child: widget.child,
    );
  }
}

/// Implementation of [GazeView]: registers the view with the gaze layer. Use [GazeView] instead.
class GazeViewImpl extends ConsumerStatefulWidget {
  /// Creates the implementation; [wrappedKey] is the widget key and the identity of the registered element.
  const GazeViewImpl({
    required this.wrappedKey,
    required this.child,
    required this.route,
    this.onGazeEnter,
    this.onGazeLeave,
    this.onGaze,
    this.onScroll,
    // left scroll area percentage of the screen
    this.scrollAreaLeft = 0.3,
    // right scroll area percentage of the screen
    this.scrollAreaRight = 0.3,
    // top scroll area percentage of the screen
    this.scrollAreaTop = 0.3,
    // bottom scroll area percentage of the screen
    this.scrollAreaBottom = 0.3,
  }) : super(key: wrappedKey);

  /// Identity of the registered element; also the widget key.
  final GlobalKey wrappedKey;

  /// The widget whose gaze is observed.
  final Widget child;

  /// The route the view belongs to.
  final String route;

  /// Width of the left scroll area as a fraction of the view's width.
  final double scrollAreaLeft;

  /// Width of the right scroll area as a fraction of the view's width.
  final double scrollAreaRight;

  /// Height of the top scroll area as a fraction of the view's height.
  final double scrollAreaTop;

  /// Height of the bottom scroll area as a fraction of the view's height.
  final double scrollAreaBottom;

  /// Called when the gaze enters the view.
  final void Function()? onGazeEnter;

  /// Called when the gaze leaves the view.
  final void Function()? onGazeLeave;

  /// Called with the gaze position while it is inside the view.
  final void Function(Offset)? onGaze;

  /// Called with the direction and a speed factor while the gaze is in a scroll area at an edge of the view; the factor grows towards the edge.
  final void Function(GazeScrollDirection, double)? onScroll;

  @override
  _GazeViewImplState createState() => _GazeViewImplState();
}

class _GazeViewImplState extends ConsumerState<GazeViewImpl> {
  late final GazeInteractiveState _gazeState;

  @override
  void initState() {
    super.initState();
    // Cache the reference to avoid accessing ref after dispose
    _gazeState = ref.read(gazeInteractiveProvider);
    _register();
  }

  @override
  void dispose() {
    // Unregister using cached reference (safe to use after dispose)
    _gazeState.unregister(key: widget.wrappedKey, type: GazeElementType.all);
    super.dispose();
  }

  void _register() {
    _gazeState.register(
      GazeElementData(
        key: widget.wrappedKey,
        route: widget.route,
        onGazeEnter: () {
          if (mounted) {
            widget.onGazeEnter?.call();
          }
        },
        onGazeLeave: () {
          if (mounted) {
            widget.onGazeLeave?.call();
          }
        },
        onGaze: (gaze) {
          if (mounted) {
            widget.onGaze?.call(gaze);
            _calculate(Rect.fromCenter(center: gaze, width: 3, height: 3));
          }
        },
      ),
    );
  }

  Future<void> _calculate(Rect rect) async {
    final bounds = widget.wrappedKey.globalPaintBounds;
    if (bounds != null) {
      // calculate top area in which scrolling happens
      final tempTop = Rect.fromLTRB(bounds.left, bounds.top, bounds.right, bounds.top + bounds.height * widget.scrollAreaTop);
      // calculate bottom area in which scrolling happens
      final tempBottom = Rect.fromLTRB(bounds.left, bounds.bottom - bounds.height * widget.scrollAreaBottom, bounds.right, bounds.bottom);
      // calculate left area in which scrolling happens
      final tempLeft = Rect.fromLTRB(bounds.left, bounds.top, bounds.left + bounds.width * widget.scrollAreaLeft, bounds.bottom);
      // calculate right area in which scrolling happens
      final tempRight = Rect.fromLTRB(bounds.right - bounds.width * widget.scrollAreaRight, bounds.top, bounds.right, bounds.bottom);
      final double maxScrollSpeed = ref.read(ref.read(gazeInteractiveProvider).scrollFactor);
      // final double maxScrollSpeed = GazeInteractive().scrollFactor;
      if (tempTop.overlaps(rect)) {
        // In top area
        // calculate scrolling factor
        final double factor = (tempTop.bottom - rect.topCenter.dy) / tempTop.height * maxScrollSpeed;
        // scroll up
        widget.onScroll?.call(GazeScrollDirection.up, factor);
      } else if (tempBottom.overlaps(rect)) {
        // In bottom area;
        // calculate scrolling factor
        final double factor = (rect.bottomCenter.dy - tempBottom.top) / tempBottom.height * maxScrollSpeed;
        // scroll down
        widget.onScroll?.call(GazeScrollDirection.down, factor);
      } else if (tempLeft.overlaps(rect)) {
        // In left area
        // calculate scrolling factor
        final double factor = (tempLeft.right - rect.right) / tempLeft.width * maxScrollSpeed;
        // scroll left
        widget.onScroll?.call(GazeScrollDirection.left, factor);
      } else if (tempRight.overlaps(rect)) {
        // In right area
        // calculate scrolling factor
        final double factor = (rect.left - tempRight.left) / tempRight.width * maxScrollSpeed;
        // scroll right
        widget.onScroll?.call(GazeScrollDirection.right, factor);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
