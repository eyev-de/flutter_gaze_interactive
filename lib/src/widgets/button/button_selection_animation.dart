//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/dwell_group.dart';
import '../../core/element_data.dart';
import '../../core/element_type.dart';
import '../../core/gaze_bounds_reporter.dart';
import '../../state.dart';

enum GazeSelectionAnimationType { progress, rise, fade }

class GazeSelectionAnimationProperties {
  GazeSelectionAnimationProperties({
    required this.route,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.gazeHitInsets = EdgeInsets.zero,
    this.gazeHitBorderRadius,
    this.borderWidth = 3,
    this.backgroundColor,
    this.animationColor,
    this.durationMs,
    this.dwellGroup = GazeDwellGroup.standard,
    this.recoverMs,
    this.color = Colors.grey,
    this.gazeInteractive = true,
    this.type = GazeSelectionAnimationType.progress,
    this.reselectable = false,
    this.reselectableCount,
    this.snappable = true,
    this.adaptiveForeground = false,
  });

  final String route;
  final BorderRadius borderRadius;

  /// Extra gaze hit area outside the element's box, per side (see `GazeButtonProperties.gazeHitInsets`). The visual is unchanged.
  final EdgeInsets gazeHitInsets;

  /// Corner radius of the gaze hit shape; `null` uses [borderRadius] (see `GazeButtonProperties.gazeHitBorderRadius`).
  final BorderRadius? gazeHitBorderRadius;
  final double borderWidth;
  final Color? backgroundColor;
  final Color? animationColor;

  /// Dwell time override of this element in ms; `null` = the dwell time of [dwellGroup] applies.
  final int? durationMs;

  /// Which persisted dwell time applies when [durationMs] is null.
  final GazeDwellGroup dwellGroup;
  final int? recoverMs;

  final Color color;
  final bool gazeInteractive;
  final GazeSelectionAnimationType type;
  final bool reselectable;
  final int? reselectableCount;
  final bool snappable;

  /// Only used with [GazeSelectionAnimationType.fade]: the text and icon color follow the (animated) background so the content stays readable
  /// while the background fades. The foreground is white on a dark and a dark color on a bright background (see
  /// [GazeSelectionAnimation] for the details). It is provided through [DefaultTextStyle] and [IconTheme], so children that set an explicit color keep it.
  final bool adaptiveForeground;
}

class GazeSelectionAnimation extends ConsumerStatefulWidget {
  GazeSelectionAnimation({required this.wrappedKey, required this.properties, required this.wrappedWidget, this.onGazed}) : super(key: wrappedKey);

  final GazeSelectionAnimationProperties properties;
  final GlobalKey wrappedKey;
  final Widget wrappedWidget;
  final void Function()? onGazed;

  @override
  _GazeSelectionAnimationState createState() => _GazeSelectionAnimationState();
}

class _GazeSelectionAnimationState extends ConsumerState<GazeSelectionAnimation> with SingleTickerProviderStateMixin {
  _GazeSelectionAnimationState();

  late AnimationController _controller;
  late Animation<Color?> _colorTween;
  late int _recoverTime;
  late int _duration;
  bool gazeIn = false;
  int _reselectionCount = 0;

  @override
  void initState() {
    super.initState();
    _register();
    _initAnimation();
  }

  void _initAnimation() {
    _reselectionCount = 0;
    _duration = _resolvedDwell();
    _recoverTime = widget.properties.recoverMs ?? ref.read(ref.read(gazeInteractiveProvider).recoverTime);
    _controller =
        AnimationController(
          duration: Duration(milliseconds: _duration),
          vsync: this,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            if (mounted) {
              _controller.reset();
              if (widget.properties.reselectable) {
                // reselectable count = null means infinite re-selections
                if (widget.properties.reselectableCount != null && _reselectionCount >= widget.properties.reselectableCount! - 1) {
                  _reselectionCount = 0;
                } else {
                  final double reselectionAcceleration = ref.read(ref.read(gazeInteractiveProvider).reselectionAcceleration);
                  final _newDuration = (_duration * reselectionAcceleration).round();
                  _reselectionCount += 1;
                  _duration = max(_newDuration, gazeInteractiveMinDuration);
                  _controller
                    ..duration = Duration(milliseconds: _duration)
                    ..forward();
                }
              }
            }
            if (widget.properties.gazeInteractive) widget.onGazed?.call();
          }
        });
    _colorTween = ColorTween(begin: widget.properties.backgroundColor, end: widget.properties.animationColor).animate(_controller);
  }

  /// The dwell time without reselection acceleration: element override, else the setting of the element's dwell group. Same chain as
  /// `GazeInteractiveState.dwellForGroup`, but read through this widget's own ref (the state's ref is only bound once a GazeContext was built).
  int _resolvedDwell() {
    final state = ref.read(gazeInteractiveProvider);
    return widget.properties.durationMs ?? ref.read(widget.properties.dwellGroup == GazeDwellGroup.keyboard ? state.keyboardDuration : state.duration);
  }

  @override
  void didUpdateWidget(covariant GazeSelectionAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.properties.durationMs != widget.properties.durationMs || oldWidget.properties.dwellGroup != widget.properties.dwellGroup) {
      // The registered element data carries the dwell info (final fields): re-register it with the new values.
      final state = ref.read(gazeInteractiveProvider);
      final bounds = _data.cachedBounds;
      state.unregister(key: widget.wrappedKey, type: GazeElementType.selectable);
      _data = _createData()..cachedBounds = bounds;
      _register();
      if (!gazeIn) {
        _duration = _resolvedDwell();
        _controller.duration = Duration(milliseconds: _duration);
      }
    }
    // The State is preserved across rebuilds (stable GlobalKey), so a tween
    // built once in initState freezes its begin/end colors. When the wrapped
    // button changes its background/animation color (e.g. a toggle button
    // flipping between active and inactive), rebuild the tween so the fade
    // animation paints the current colors instead of the stale initial ones.
    if (oldWidget.properties.backgroundColor != widget.properties.backgroundColor || oldWidget.properties.animationColor != widget.properties.animationColor) {
      _colorTween = ColorTween(begin: widget.properties.backgroundColor, end: widget.properties.animationColor).animate(_controller);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(ref.read(gazeInteractiveProvider).duration, (previous, next) => _onDwellSettingChanged())
      ..listen(ref.read(gazeInteractiveProvider).keyboardDuration, (previous, next) => _onDwellSettingChanged())
      ..listen(ref.read(gazeInteractiveProvider).recoverTime, (previous, next) {
        _recoverTime = next;
      });
    return GazeBoundsReporter(
      onBounds: (rect) => _data.cachedBounds = rect,
      child: Stack(
        children: [
          _wrappedWidget(),
          if (widget.properties.gazeInteractive)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: widget.properties.borderRadius,
                    border: Border.all(color: gazeIn ? widget.properties.color : Colors.transparent, width: widget.properties.borderWidth),
                  ),
                ),
              ),
            ),
          if (widget.properties.gazeInteractive &&
              (widget.properties.type == GazeSelectionAnimationType.progress || widget.properties.type == GazeSelectionAnimationType.rise))
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(borderRadius: widget.properties.borderRadius),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      if (widget.properties.type == GazeSelectionAnimationType.rise) {
                        return Transform(
                          transform: Matrix4.diagonal3Values(1, _controller.value, 1),
                          alignment: Alignment.bottomCenter,
                          origin: const Offset(0, 1),
                          child: child,
                        );
                      }
                      return Transform(
                        transform: Matrix4.diagonal3Values(_controller.value, 1, 1),
                        alignment: Alignment.centerLeft,
                        origin: const Offset(0, 1),
                        child: child,
                      );
                    },
                    child: Container(color: widget.properties.color.withValues(alpha: 0.5)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _onDwellSettingChanged() {
    _duration = _resolvedDwell();
    _controller.duration = Duration(milliseconds: _duration);
  }

  Widget _wrappedWidget() {
    if (widget.properties.backgroundColor == null) return widget.wrappedWidget;
    switch (widget.properties.type) {
      case GazeSelectionAnimationType.progress:
      case GazeSelectionAnimationType.rise:
        return Material(color: widget.properties.backgroundColor, borderRadius: widget.properties.borderRadius, child: widget.wrappedWidget);
      case GazeSelectionAnimationType.fade:
        return AnimatedBuilder(
          animation: _colorTween,
          builder: (context, child) {
            final background = !widget.properties.gazeInteractive ? widget.properties.backgroundColor : _colorTween.value;
            var content = widget.wrappedWidget;
            if (widget.properties.adaptiveForeground) {
              // Merged INSIDE the Material: the Material installs its own DefaultTextStyle, which would hide a merge placed around it.
              final foreground = _adaptiveForeground(context, background);
              content = DefaultTextStyle.merge(
                style: TextStyle(color: foreground),
                child: IconTheme.merge(
                  data: IconThemeData(color: foreground),
                  child: content,
                ),
              );
            }
            return Material(color: background, borderRadius: widget.properties.borderRadius, child: content);
          },
        );
    }
  }

  /// Readable foreground for the current fade [background]: a translucent background is composited over the theme's surface color first (what
  /// the user actually sees), then a dark background gets white and a bright one the theme's `onPrimary` (when that is dark itself) or black.
  /// A hard switch on the estimated brightness, so it depends on the color only and does not flicker.
  Color _adaptiveForeground(BuildContext context, Color? background) {
    final scheme = Theme.of(context).colorScheme;
    var effective = background ?? scheme.surface;
    if (effective.a < 1) effective = Color.alphaBlend(effective, scheme.surface);
    if (ThemeData.estimateBrightnessForColor(effective) == Brightness.dark) {
      return Colors.white;
    }
    final dark = ThemeData.estimateBrightnessForColor(scheme.onPrimary) == Brightness.dark ? scheme.onPrimary : Colors.black;
    return dark;
  }

  @override
  void activate() {
    super.activate();
    // deactivate() unregistered: a GlobalKey reparenting (deactivate + activate within one frame) keeps this State alive, so register again.
    // register() is idempotent per key.
    _register();
  }

  @override
  void deactivate() {
    ref.read(gazeInteractiveProvider).unregister(key: widget.wrappedKey, type: GazeElementType.selectable);
    super.deactivate();
  }

  @override
  void dispose() {
    if (mounted) _controller.dispose();
    super.dispose();
  }

  // Created once so the GazeBoundsReporter can push fresh bounds into the same
  // object that is registered in the gaze hit-test list.
  late GazeSelectableData _data = _createData();

  GazeSelectableData _createData() => GazeSelectableData(
    key: widget.wrappedKey,
    route: widget.properties.route,
    snappable: widget.properties.snappable,
    dwellMs: widget.properties.durationMs,
    dwellGroup: widget.properties.dwellGroup,
    onGazeEnter: () {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => gazeIn = true);
          // Every new look starts a fresh reselection series: a count left
          // over from an earlier visit (gaze left before the series ended)
          // would otherwise cut the next series short - a single tap left the
          // count at 1, so holding the key next time fired only once.
          _reselectionCount = 0;
          _duration = _resolvedDwell();
          _controller
            ..duration = Duration(milliseconds: _duration)
            ..forward();
        }
      });
    },
    onGazeLeave: () {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => gazeIn = false);
          _recoverTime = widget.properties.recoverMs ?? ref.read(ref.read(gazeInteractiveProvider).recoverTime);
          _controller
            ..duration = Duration(milliseconds: _recoverTime)
            ..reverse();
        }
      });
    },
  );

  void _register() {
    // Programmatic activation used by external drivers (e.g. snap-to-item):
    // fires the same tap a completed gaze selection would, regardless of the
    // gazeInteractive gate (the driver owns the dwell in that case).
    _data.onActivate = () => widget.onGazed?.call();
    ref.read(gazeInteractiveProvider).register(_data);
  }
}
