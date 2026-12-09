//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import 'gaze_scrollable_impl.dart';

/// Size preset of the arrow indicators of a [GazeScrollable].
enum GazeScrollableIndicatorSize {
  /// A compact indicator.
  small,

  /// A medium indicator.
  medium,

  /// A large indicator.
  large;

  /// Size of the indicator of a vertical scrollable (width x height); swapped for a horizontal one.
  Size get size {
    return switch (this) {
      GazeScrollableIndicatorSize.small => const Size(40, 32),
      GazeScrollableIndicatorSize.medium => const Size(50, 45),
      GazeScrollableIndicatorSize.large => const Size(200, 60),
    };
  }

  /// Padding between the indicator's edge and its arrow icon.
  EdgeInsets get padding {
    return switch (this) {
      GazeScrollableIndicatorSize.small => const EdgeInsets.all(3),
      GazeScrollableIndicatorSize.medium => const EdgeInsets.all(5),
      GazeScrollableIndicatorSize.large => const EdgeInsets.all(10),
    };
  }
}

/// Scrolls [controller] by gaze: looking at the start or end edge area of [child] scrolls it, arrow indicators show the possible directions.
class GazeScrollable extends StatefulWidget {
  /// Creates a gaze scrollable around [child] on [route].
  const GazeScrollable({
    Key? key,
    required this.route,
    required this.child,
    required this.controller,
    this.indicatorSize = GazeScrollableIndicatorSize.medium,
    this.axis = Axis.vertical,
  }) : super(key: key);

  /// The route the scrollable belongs to.
  final String route;

  /// The scrollable content, which is driven by [controller].
  final Widget child;

  /// The controller of the scrollable inside [child]; it is scrolled by gaze.
  final ScrollController controller;

  /// Size preset of the arrow indicators.
  final GazeScrollableIndicatorSize indicatorSize;

  /// Scroll direction. Vertical dwells at the top/bottom edge of the child, horizontal at the left/right edge.
  final Axis axis;

  @override
  State<GazeScrollable> createState() => _GazeScrollableState();
}

class _GazeScrollableState extends State<GazeScrollable> {
  // Identity of this scrollable in the gaze layer. Owned by the state: a key created with every widget instance would remount the whole
  // subtree (and reset the scroll position) whenever the parent rebuilds.
  final GlobalKey _gazeInteractiveKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final axis = widget.axis;
    final indicatorSize = widget.indicatorSize;
    return GazeScrollableImpl(
      route: widget.route,
      controller: widget.controller,
      wrappedKey: _gazeInteractiveKey,
      axis: axis,
      // The indicator is a capsule lying across the scroll edge: wide and flat at the top/bottom, tall and narrow on the sides.
      indicatorWidth: axis == Axis.vertical ? indicatorSize.size.width : indicatorSize.size.height,
      indicatorHeight: axis == Axis.vertical ? indicatorSize.size.height : indicatorSize.size.width,
      indicatorInnerPadding: indicatorSize.padding,
      child: widget.child,
    );
  }
}
