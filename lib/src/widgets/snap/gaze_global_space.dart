//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Lets its [child] use GLOBAL (screen) coordinates: the child is laid out at this widget's size, but everything it positions or paints at `(x, y)` ends
/// up where the global point `(x, y)` is on screen, wherever this widget currently sits. The conversion happens in the render object (layout / paint /
/// hit-test transform of the current frame), so no render box has to be read while building and it follows a moved, resized or re-parented widget without
/// a rebuild.
class GazeGlobalSpace extends SingleChildRenderObjectWidget {
  /// Creates the global coordinate space around [child].
  const GazeGlobalSpace({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => RenderGazeGlobalSpace();
}

/// Render object of [GazeGlobalSpace]: a [RenderProxyBox] that paints its child through the inverse of its own local-to-global transform.
class RenderGazeGlobalSpace extends RenderProxyBox {
  /// Creates the render object.
  RenderGazeGlobalSpace();

  /// Maps global points to this box's local space, or identity while it is detached or the transform is not invertible.
  Matrix4 _globalToLocal() {
    if (!attached) return Matrix4.identity();
    final inverse = Matrix4.tryInvert(getTransformTo(null));
    return inverse ?? Matrix4.identity();
  }

  /// The local-to-global transform the child was last painted with.
  Matrix4? _paintedWith;

  /// Identifies the running watch; attaching starts a new one, detaching ends it.
  int _watch = 0;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _watchMoves(++_watch);
  }

  @override
  void detach() {
    _watch++;
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    _paintedWith = getTransformTo(null);
    context.pushTransform(needsCompositing, offset, _globalToLocal(), (context, offset) => context.paintChild(child, offset));
  }

  /// A box that only moved (an ancestor's offset changed) is not repainted when a repaint boundary above it caches its layer: after every frame the
  /// transform is compared with the painted one and a difference repaints the box (in the next frame).
  void _watchMoves(int watch) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (watch != _watch || !attached) return;
      final painted = _paintedWith;
      if (painted != null && getTransformTo(null) != painted) markNeedsPaint();
      _watchMoves(watch);
    });
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.multiply(_globalToLocal());

  /// Passive: the global space is for drawing only, the child is never hit.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => false;
}
