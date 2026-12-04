//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../core/gaze_pointer_style.dart';

/// The gaze pointer ring in the given [style]. Provider-free and shared by the in-app snap visuals and the Skyle overlay pointer, so every place that draws
/// the pointer draws exactly the same thing. Always occupies a [size] square (default [GazePointerStyle.size]), so callers center it by half the size.
///
/// [applyOpacity] is off where the opacity (and a fade-out while the gaze rests) is applied around the ring by the caller.
class GazePointerRing extends StatelessWidget {
  /// Creates the ring in [style]; [size] and [color] override the style's values.
  const GazePointerRing({super.key, required this.style, this.size, this.color, this.applyOpacity = true});

  /// The look of the ring.
  final GazePointerStyle style;

  /// Overrides [GazePointerStyle.size] (diameter in logical px).
  final double? size;

  /// Overrides [GazePointerStyle.color].
  final Color? color;

  /// Whether [GazePointerStyle.opacity] is applied to the ring's color.
  final bool applyOpacity;

  @override
  Widget build(BuildContext context) {
    final diameter = size ?? style.size;
    final base = color ?? style.color;
    final paint = applyOpacity ? base.withValues(alpha: style.opacity) : base;
    // A border of half the diameter or more is a filled disc (the "dot" configuration).
    final filled = style.borderWidth * 2 >= diameter;
    // The thin dark halo keeps the ring visible on backgrounds of its own color.
    final halo = [BoxShadow(color: Colors.black.withValues(alpha: 0.35 * (applyOpacity ? style.opacity : 1)), blurRadius: 2, spreadRadius: 0.5)];
    return SizedBox.square(
      dimension: diameter,
      child: DecoratedBox(
        decoration: filled
            ? BoxDecoration(shape: BoxShape.circle, color: paint, boxShadow: halo)
            : BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: paint, width: style.borderWidth),
                boxShadow: halo,
              ),
        child: style.centerDot && !filled
            ? Center(
                child: GazePointerCenterDot(style: style, color: color, applyOpacity: applyOpacity),
              )
            : null,
      ),
    );
  }
}

/// The [GazePointerStyle.centerDot]: in the ring's center, and on the real gaze point inside the snap highlight. Shared by the in-app snap visuals and the
/// Skyle overlay pointer.
class GazePointerCenterDot extends StatelessWidget {
  /// Creates the dot in [style]; [color] overrides the style's color.
  const GazePointerCenterDot({super.key, required this.style, this.color, this.applyOpacity = true});

  /// The look of the dot (diameter, color, opacity).
  final GazePointerStyle style;

  /// Overrides [GazePointerStyle.color].
  final Color? color;

  /// Whether [GazePointerStyle.opacity] is applied to the dot's color.
  final bool applyOpacity;

  @override
  Widget build(BuildContext context) {
    final base = color ?? style.color;
    return SizedBox.square(
      dimension: style.centerDotDiameter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: applyOpacity ? base.withValues(alpha: style.opacity) : base,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 2, spreadRadius: 0.5)],
        ),
      ),
    );
  }
}
