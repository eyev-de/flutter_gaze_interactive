//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../core/gaze_pointer_style.dart';
import 'gaze_pointer_ring.dart';

/// Duration of the morph between the gaze pointer ring and the snap highlight box, both ways.
/// Short and front-loaded (see [gazeSnapMorphEased]): the box must keep up with gaze hopping across
/// icons, a slow start reads as lag.
const Duration gazeSnapMorphDuration = Duration(milliseconds: 140);

/// Glide of the box from one target to the next while it stays snapped.
const Duration gazeSnapHopDuration = Duration(milliseconds: 160);

/// Eases a linear morph value so both directions start fast: ease-out while opening into the box,
/// ease-in (fast at 1) while closing back into the ring.
double gazeSnapMorphEased(double linear, {required bool opening}) => opening ? Curves.easeOutCubic.transform(linear) : Curves.easeInCubic.transform(linear);

/// The "Snap to Item" highlight as a morph of the gaze pointer ring: at [morph] 0 it is the
/// ring centered on the real gaze point, at 1 the highlight box on [box]; in between, position,
/// size, corner radius, fill and glow are interpolated. With [GazePointerStyle.centerDot] the dot
/// stays on the real (unsnapped) [gaze], clamped into the frame. Provider-free and shared by the in-app
/// snap visuals and external overlays; all coordinates are the caller's local ones.
/// Returns positioned children - place it in a Stack that covers the coordinate space.
class GazeSnapMorph extends StatelessWidget {
  /// Creates the morph; see the field docs for the inputs.
  const GazeSnapMorph({
    super.key,
    required this.style,
    required this.gaze,
    required this.box,
    required this.morph,
    required this.contraction,
    required this.flash,
    this.borderRadius,
    this.outset = 0,
  });

  /// The pointer look (color, size, border width, opacity, center dot).
  final GazePointerStyle style;

  /// The real (unsnapped) gaze point, where the ring end of the morph sits.
  final Offset gaze;

  /// The highlight rect including its dwell outset.
  final Rect box;

  /// Eased 0 (ring) .. 1 (box), see [gazeSnapMorphEased].
  final double morph;

  /// Dwell progress of the contracting border, 0 (resting outset) .. 1 (landed on the element).
  final double contraction;

  /// Click-confirm pulse, 0 (rest) .. 1 (peak).
  final double flash;

  /// Corner radii of the snapped ELEMENT (not of the box), or null when its shape is unknown: the box then keeps its fixed radius of `12 - 4 * contraction`.
  /// When set, the box is concentric to the element: every corner radius is the element's (clamped to the element size) plus [outset].
  final BorderRadius? borderRadius;

  /// How far [box] is inflated around the element (logical px), so the element is `box.deflate(outset)`. Only read together with [borderRadius].
  final double outset;

  @override
  Widget build(BuildContext context) {
    final t = morph.clamp(0.0, 1.0);
    final ring = Rect.fromCenter(center: gaze, width: style.size, height: style.size);
    final rect = Rect.lerp(ring, box, t)!;
    final children = <Widget>[
      Positioned.fromRect(
        rect: rect,
        // The element size comes from the final box, not from the morphing rect, so the radius does not depend on the morph progress.
        child: GazeSnapHighlightBox(
          style: style,
          contraction: contraction,
          flash: flash,
          morph: t,
          borderRadius: borderRadius,
          outset: outset,
          elementSize: borderRadius == null ? null : _deflatedSize(box, outset),
        ),
      ),
    ];
    if (style.centerDot) {
      final r = style.centerDotDiameter / 2;
      final inner = rect.deflate(r);
      final dot = inner.isEmpty ? rect.center : Offset(gaze.dx.clamp(inner.left, inner.right), gaze.dy.clamp(inner.top, inner.bottom));
      children.add(
        Positioned(
          left: dot.dx - r,
          top: dot.dy - r,
          child: GazePointerCenterDot(style: style),
        ),
      );
    }
    return Stack(clipBehavior: Clip.none, children: children);
  }
}

Size _deflatedSize(Rect box, double outset) => Size(math.max(0, box.width - 2 * outset), math.max(0, box.height - 2 * outset));

/// The decoration of the snap highlight box in the gaze pointer [style] (color, border width,
/// opacity); [morph] < 1 blends it toward the pointer ring (see [GazeSnapMorph]).
class GazeSnapHighlightBox extends StatelessWidget {
  /// Creates the box; see the field docs for the inputs.
  const GazeSnapHighlightBox({
    super.key,
    required this.style,
    required this.contraction,
    required this.flash,
    this.morph = 1,
    this.borderRadius,
    this.outset = 0,
    this.elementSize,
  });

  /// The pointer look (color, border width, opacity).
  final GazePointerStyle style;

  /// Resting fill alpha; the dwell contraction and click flash brighten it on top.
  static const double _fillOpacity = 0.15;

  /// Dwell progress of the contracting border, 0 (resting outset) .. 1 (landed on the element).
  final double contraction;

  /// Click-confirm pulse, 0 (rest) .. 1 (peak).
  final double flash;

  /// Eased 0 (pointer ring: round, no fill, no glow) .. 1 (highlight box).
  final double morph;

  /// Corner radii of the snapped element, or null (unknown shape): the box then has the fixed radius `12 - 4 * contraction`. When set, the box radius at
  /// [morph] 1 is concentric to the element: its corner radii clamped to the element size (as Flutter does) plus [outset]. The ring (morph 0) is
  /// a circle and the radius is interpolated in between.
  final BorderRadius? borderRadius;

  /// How far the box is inflated around the element (logical px). Only read together with [borderRadius].
  final double outset;

  /// Size of the element the box surrounds, used to clamp [borderRadius]. Defaults to the box's own size minus [outset] on every side (right for
  /// morph 1; [GazeSnapMorph] passes the final size while the rect still morphs).
  final Size? elementSize;

  /// The corner radii of the box at morph 1 for an element of [element] size: [borderRadius] clamped to the element, plus [outset].
  static BorderRadius concentricRadius(BorderRadius borderRadius, Size element, double outset) {
    final rrect = borderRadius.toRRect(Offset.zero & element).scaleRadii();
    Radius grow(Radius r) => Radius.elliptical(r.x + outset, r.y + outset);
    return BorderRadius.only(
      topLeft: grow(rrect.tlRadius),
      topRight: grow(rrect.trRadius),
      bottomLeft: grow(rrect.blRadius),
      bottomRight: grow(rrect.brRadius),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = style.color;
    // The fill brightens by two thirds over the dwell (0.15 -> 0.25).
    final fillAlpha = (_fillOpacity * (1 + 2 / 3 * contraction) * morph + 0.25 * flash).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final half = constraints.biggest.shortestSide / 2;
        // A ring whose border covers its radius is the filled dot configuration: keep it filled
        // while it opens up into the box.
        final filledRing = style.borderWidth >= half;
        final shape = borderRadius;
        final BorderRadius radius;
        if (shape == null) {
          radius = BorderRadius.circular(lerpDouble(half, 12 - 4 * contraction, morph)!);
        } else {
          final size = elementSize ?? Size(math.max(0, constraints.maxWidth - 2 * outset), math.max(0, constraints.maxHeight - 2 * outset));
          radius = BorderRadius.lerp(BorderRadius.circular(half), concentricRadius(shape, size, outset), morph)!;
        }
        final border = Color.lerp(accent, Colors.white, 0.7 * flash)!.withValues(alpha: style.opacity + (1 - style.opacity) * flash);
        // Flash-and-pop confirming the click: the box briefly scales up and flares toward white.
        return Transform.scale(
          scale: 1.0 + 0.06 * flash,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: filledRing && morph < 1
                  ? Color.lerp(border, Color.lerp(accent, Colors.white, 0.5 * flash)!.withValues(alpha: fillAlpha), morph)
                  : Color.lerp(accent, Colors.white, 0.5 * flash)!.withValues(alpha: fillAlpha),
              borderRadius: radius,
              border: Border.all(color: border, width: style.borderWidth.clamp(0.0, half)),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: (0.18 + 0.22 * contraction) * morph + 0.30 * flash),
                  blurRadius: 8 + 6 * flash,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
