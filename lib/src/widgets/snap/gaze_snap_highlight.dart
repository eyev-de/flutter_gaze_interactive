//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/gaze_pointer_style.dart';
import 'gaze_pointer_ring.dart';
import 'gaze_snap_highlight_box.dart';

/// Duration of the click-confirm pulse that plays when [GazeSnapHighlight.fireTick] changes.
const Duration _firePulseDuration = Duration(milliseconds: 340);

/// Duration of the glide that smooths every jump of the dwell contraction (target switch, post-click spring-back).
const Duration _contractionGlideDuration = Duration(milliseconds: 150);

/// Resting outset (logical px) of the highlight box around the target at dwell progress 0.
const double _restingOutset = 14;

/// Outset (logical px) the box contracts by while the dwell runs: at progress 1 the outset is `_restingOutset - _contractionRange`.
const double _contractionRange = 12;

/// The "Snap to Item" visuals as one provider-free, animated layer: the gaze pointer ring morphs into a highlight box around the snapped target, glides from
/// one target to the next, contracts onto the element while the dwell runs, pulses when the click fires and morphs back into the ring when the snap is
/// released. Shared by the in-app snap of gaze_interactive and an external overlay; everything is a parameter, no provider is read.
///
/// Place it as a full-size layer (for example `Positioned.fill` in a [Stack]): [targetRect] and [rawGaze] are LOCAL to this widget's own box, the caller
/// converts from whatever space the gaze and the elements live in. The layer is passive and never intercepts input.
///
/// While free (no target, no running morph) it draws the plain [GazePointerRing] at [rawGaze] (unless [showRingWhenFree] is off), so callers do not need to
/// hide and re-show their own ring around a snap: the ring is only drawn when the morph is at rest, never on top of a morph.
class GazeSnapHighlight extends StatefulWidget {
  /// Creates the snap visuals; see the field docs for the inputs.
  const GazeSnapHighlight({
    super.key,
    required this.style,
    required this.targetRect,
    required this.rawGaze,
    required this.progress,
    required this.fireTick,
    this.showRingWhenFree = true,
    this.targetBorderRadius,
  });

  /// The pointer look. The box takes color, border width and opacity from it, the ring additionally its size and [GazePointerStyle.centerDot].
  final GazePointerStyle style;

  /// Bounds of the snapped element in this widget's local coordinates, or null while nothing is snapped. A change from null to a rect morphs the ring into
  /// the box, a change between two rects hops, a change back to null morphs into the ring again.
  final Rect? targetRect;

  /// The real (unsnapped) gaze point in this widget's local coordinates: where the ring is drawn while free, and where the morph starts and ends.
  final Offset rawGaze;

  /// Dwell progress of the snapped target, 0..1 (the click fires at 1). The box border contracts from its resting outset onto the element bounds with it.
  final double progress;

  /// Counter that is bumped whenever the snap dwell fires; every change plays the click-confirm pulse once.
  final int fireTick;

  /// Whether the [GazePointerRing] is drawn at [rawGaze] while free. Turn off when the caller draws its own pointer.
  final bool showRingWhenFree;

  /// Corner radii of the snapped element's visual shape, or null when unknown (the box then keeps its fixed radius). When set, the box is concentric to the
  /// element: element radius (clamped to the element size) plus the current outset, so a circular button gets a circular box. A hop between two targets
  /// interpolates the radius together with the rect.
  final BorderRadius? targetBorderRadius;

  @override
  State<GazeSnapHighlight> createState() => _GazeSnapHighlightState();
}

class _GazeSnapHighlightState extends State<GazeSnapHighlight> with TickerProviderStateMixin {
  /// Click-confirm pulse. The visible flash and pop follow sin(pi * t) of the controller value, so both rest at zero before the pulse starts and after it
  /// completes. Built in initState (not as a lazy `late final`) so the Ticker's inherited-widget lookup always runs while the element is active - a lazy init
  /// first touched from dispose() would look up a deactivated ancestor and assert.
  late final AnimationController _firePulse;

  /// Linear 0 = pointer ring at the real gaze, 1 = highlight box on the target; eased per direction ([_opening], see [gazeSnapMorphEased]).
  late final AnimationController _morph;
  bool _opening = true;

  /// The last snapped target, kept while the box morphs back into the ring.
  Rect? _target;

  /// The corner radii of [_target] (null = unknown), kept together with it.
  BorderRadius? _targetRadius;

  @override
  void initState() {
    super.initState();
    _firePulse = AnimationController(vsync: this, duration: _firePulseDuration);
    _morph = AnimationController(vsync: this, duration: gazeSnapMorphDuration);
    // Mounted while already snapped (page switch): show the box right away instead of replaying the morph.
    _target = widget.targetRect;
    _targetRadius = widget.targetBorderRadius;
    if (_target != null) _morph.value = 1;
  }

  @override
  void didUpdateWidget(GazeSnapHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.targetRect;
    if (next != null) {
      _target = next;
      _targetRadius = widget.targetBorderRadius;
      // Hops between targets glide (RectTween below); only a snap from nothing morphs - and a morph still closing (gaze left one icon, entered the next) turns
      // around from where it is.
      if (oldWidget.targetRect == null) _morphTo(opening: true);
    } else if (oldWidget.targetRect != null) {
      _morphTo(opening: false);
    }
    if (widget.fireTick != oldWidget.fireTick) _firePulse.forward(from: 0);
  }

  /// Runs the morph in the given direction, starting from the currently SHOWN state: the two directions use different easings, so the linear value is
  /// re-mapped to keep the eased one continuous (no jump when a close is interrupted by the next snap, or vice versa).
  void _morphTo({required bool opening}) {
    if (opening != _opening && _morph.isAnimating) {
      final shown = gazeSnapMorphEased(_morph.value, opening: _opening);
      _morph.value = opening ? 1 - math.pow(1 - shown, 1 / 3).toDouble() : math.pow(shown, 1 / 3).toDouble();
    }
    _opening = opening;
    opening ? _morph.forward() : _morph.reverse();
  }

  @override
  void dispose() {
    _firePulse.dispose();
    _morph.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _morph,
        builder: (context, _) {
          final target = _target;
          if (target == null || _morph.isDismissed) {
            // At rest and free: the plain ring. Never drawn while a morph runs (the morph IS the ring then), so it cannot double-draw.
            if (widget.targetRect == null && widget.showRingWhenFree) return _FreeRing(style: widget.style, gaze: widget.rawGaze);
            return const SizedBox.shrink();
          }
          return _SnapMorphLayer(
            style: widget.style,
            target: target,
            targetRadius: _targetRadius,
            gaze: widget.rawGaze,
            progress: widget.progress,
            // Without the free ring (another layer draws the gaze ring) the box must not morph out of a second ring: it appears as the box right away.
            morph: widget.showRingWhenFree ? gazeSnapMorphEased(_morph.value, opening: _opening) : 1,
            firePulse: _firePulse,
          );
        },
      ),
    );
  }
}

/// The plain [GazePointerRing] at [gaze] (local coordinates): the free state of the highlight layer.
class _FreeRing extends StatelessWidget {
  const _FreeRing({required this.style, required this.gaze});

  final GazePointerStyle style;
  final Offset gaze;

  @override
  Widget build(BuildContext context) {
    final half = style.size / 2;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: gaze.dx - half,
          top: gaze.dy - half,
          child: GazePointerRing(style: style),
        ),
      ],
    );
  }
}

/// The running morph / snapped state: contraction and hop tweens around [GazeSnapMorph].
class _SnapMorphLayer extends StatelessWidget {
  const _SnapMorphLayer({
    required this.style,
    required this.target,
    required this.targetRadius,
    required this.gaze,
    required this.progress,
    required this.morph,
    required this.firePulse,
  });

  final GazePointerStyle style;
  final Rect target;
  final BorderRadius? targetRadius;
  final Offset gaze;
  final double progress;

  /// Eased, see [gazeSnapMorphEased].
  final double morph;
  final Animation<double> firePulse;

  @override
  Widget build(BuildContext context) {
    // Dwell countdown, AssistiveTouch style: while the time-on-target dwell runs, the border contracts from its resting outset down onto the element bounds,
    // and the click fires when it lands (progress 1). The contraction is eased over the dwell, and the outer tween smooths every jump in the raw progress
    // (target switch, post-click spring-back) with an ease-in-out glide instead of a hard snap.
    final targetInflatePx = _restingOutset - _contractionRange * Curves.easeInOut.transform(progress.clamp(0.0, 1.0));

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: _restingOutset, end: targetInflatePx),
      duration: _contractionGlideDuration,
      curve: Curves.easeInOut,
      builder: (context, inflatePx, _) {
        final contraction = ((_restingOutset - inflatePx) / _contractionRange).clamp(0.0, 1.0);

        // The hop between two targets: short and without overshoot so it keeps up with fast hops across icons. No begin: the first frame starts on the
        // target itself.
        return TweenAnimationBuilder<_SnapShape>(
          tween: _SnapShapeTween(end: _SnapShape(target, targetRadius)),
          duration: gazeSnapHopDuration,
          curve: Curves.easeOutCubic,
          builder: (context, shape, _) {
            final box = shape.rect.inflate(inflatePx);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: firePulse,
                    builder: (context, _) => GazeSnapMorph(
                      style: style,
                      gaze: gaze,
                      box: box,
                      morph: morph,
                      contraction: contraction,
                      flash: math.sin(math.pi * firePulse.value),
                      borderRadius: shape.radius,
                      outset: inflatePx,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// The animated part of a snap target: its rect and (optional) element corner radii.
@immutable
class _SnapShape {
  const _SnapShape(this.rect, this.radius);

  final Rect rect;
  final BorderRadius? radius;

  @override
  bool operator ==(Object other) => other is _SnapShape && other.rect == rect && other.radius == radius;

  @override
  int get hashCode => Object.hash(rect, radius);
}

/// Hop tween over rect and radius. An unknown radius (null) has nothing to interpolate: a hop from or to such a target switches the radius at the half
/// way point, while two known radii interpolate smoothly.
class _SnapShapeTween extends Tween<_SnapShape> {
  _SnapShapeTween({super.end});

  @override
  _SnapShape lerp(double t) {
    final a = begin!;
    final b = end!;
    final from = a.radius;
    final to = b.radius;
    final BorderRadius? radius = from != null && to != null ? BorderRadius.lerp(from, to, t) : (t < 0.5 ? from : to);
    return _SnapShape(Rect.lerp(a.rect, b.rect, t)!, radius);
  }
}
