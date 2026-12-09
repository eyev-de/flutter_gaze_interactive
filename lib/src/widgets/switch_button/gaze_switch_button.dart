//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../button/gaze_button.dart';

part 'gaze_switch_button.g.dart';

/// Briefly turns false after a toggle (300 ms) to hide the ON / OFF label while the switch animates; true while idle.
@riverpod
class SwitchButtonToggleWithDelay extends _$SwitchButtonToggleWithDelay {
  Timer? _restoreTimer;

  @override
  bool build({required GlobalKey key}) {
    ref.onDispose(() => _restoreTimer?.cancel());
    return true;
  }

  /// Hides the label for 300 ms.
  void toggle() {
    _restoreTimer?.cancel();
    state = false;
    _restoreTimer = Timer(const Duration(milliseconds: 300), () {
      if (!ref.mounted) return;
      state = true;
    });
  }
}

/// Whether the value of the switch changed with the last widget update, as opposed to a rebuild with the same value.
@riverpod
class SwitchButtonChanged extends _$SwitchButtonChanged {
  @override
  bool? build({required GlobalKey key}) => false;

  /// Whether the value changed with the last widget update.
  bool? get isChanged => state;
  set isChanged(bool? value) => state = value;
}

/// Appearance and behavior of a [GazeSwitchButton].
class GazeSwitchButtonProperties {
  /// Creates the properties.
  GazeSwitchButtonProperties({
    this.gazeInteractive = true,
    this.showLabel = true,
    this.labelTextStyle,
    this.activeColor = Colors.blue,
    this.inactiveColor = Colors.pink,
    this.inactiveDisabledColor = Colors.grey,
    this.activeDisabledColor = Colors.grey,
    this.backgroundColor,
    this.size = const Size(80, 80),
    this.margin = const EdgeInsets.fromLTRB(10, 33, 10, 33),
    this.dwellMs,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
  });

  /// Whether the switch can be activated by gaze; a switch without [GazeSwitchButton.onChanged] never can.
  final bool gazeInteractive;

  /// Whether the ON / OFF label is shown on the switch.
  final bool showLabel;

  /// Text style of the label; its color is replaced by the state color.
  final TextStyle? labelTextStyle;

  /// Color of the off state while the switch is disabled.
  final Color inactiveDisabledColor;

  /// Color of the on state while the switch is disabled.
  final Color activeDisabledColor;

  /// Color of the off state.
  final Color inactiveColor;

  /// Color of the on state.
  final Color activeColor;

  /// Color the state color is blended onto as the switch background; `null` = black.
  final Color? backgroundColor;

  /// Size of the switch.
  final Size size;

  /// Margin of the rotating knob inside the switch.
  final EdgeInsets margin;

  /// Dwell time override in ms; `null` = the default dwell time applies.
  final int? dwellMs;

  /// Corner radii of the switch; also the shape of its snap box. Half of the shorter side of [size] makes it round.
  final BorderRadius borderRadius;
}

/// A switch that is toggled by gaze: shows an ON / OFF state with an animated rotating knob.
class GazeSwitchButton extends ConsumerStatefulWidget {
  /// Creates a switch on [route] showing [value]; [onChanged] is called with the new value when it is activated.
  GazeSwitchButton({super.key, required this.route, required this.value, required this.onChanged, required this.properties});

  /// The route the switch belongs to.
  final String route;

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value when the switch is activated; `null` disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Appearance and behavior of the switch.
  final GazeSwitchButtonProperties properties;

  @override
  _GazeSwitchButtonState createState() => _GazeSwitchButtonState();
}

class _GazeSwitchButtonState extends ConsumerState<GazeSwitchButton> with SingleTickerProviderStateMixin {
  _GazeSwitchButtonState();

  late final AnimationController _controller;
  late final Animation<double> _animation;

  final GlobalKey globalKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    _animation = Tween<double>(begin: math.pi, end: math.pi / 2).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticInOut));
    if (widget.value) {
      _controller.forward();
    }
    // // Change to initial value if value has not changed
    _controller.addStatusListener((status) {
      final changed = ref.watch(switchButtonChangedProvider(key: globalKey));
      if (changed == true) return;
      if (status == AnimationStatus.dismissed && widget.value == true) {
        _controller.forward();
      }
      if (status == AnimationStatus.completed && widget.value == false) {
        _controller.reverse();
      }
    });
  }

  @override
  void dispose() {
    if (mounted) _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant GazeSwitchButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        ref.read(switchButtonChangedProvider(key: globalKey).notifier).isChanged = oldWidget.value != widget.value;
      }
    });
    // toggle if value changed
    if (oldWidget.value != widget.value) {
      _toggle();
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Color.alphaBlend(_color(widget.value).withValues(alpha: 0.1), widget.properties.backgroundColor ?? Colors.black);
    return GazeButton(
      properties: GazeButtonProperties(
        route: widget.route,
        animationDuration: widget.properties.dwellMs,
        innerPadding: EdgeInsets.zero,
        borderRadius: widget.properties.borderRadius,
        gazeInteractive: widget.onChanged != null && widget.properties.gazeInteractive,
      ),
      onTap: widget.onChanged == null
          ? null
          : () async {
              _toggle();
              ref.read(switchButtonToggleWithDelayProvider(key: globalKey).notifier).toggle();
              widget.onChanged!(!widget.value);
            },
      child: AnimatedContainer(
        width: widget.properties.size.width,
        height: widget.properties.size.height,
        duration: const Duration(milliseconds: 300),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: widget.properties.borderRadius,
          color: color,
          border: Border.all(color: _color(widget.value), width: 3),
        ),
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Stack(
              children: [
                Transform.rotate(
                  angle: _animation.value,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: widget.properties.margin,
                    decoration: BoxDecoration(color: _color(widget.value), borderRadius: BorderRadius.circular(5)),
                  ),
                ),
                if (widget.properties.showLabel)
                  _GazeSwitchButtonLabel(
                    color: color,
                    value: widget.value,
                    opacity: ref.watch(switchButtonToggleWithDelayProvider(key: globalKey)) ? 1 : 0,
                    style: widget.properties.labelTextStyle?.copyWith(color: _color(widget.value)),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _toggle() {
    if (_controller.status == AnimationStatus.completed) {
      _controller.reverse();
    } else if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  Color _color(bool toggled) {
    if (widget.onChanged == null) {
      if (toggled) return widget.properties.activeDisabledColor;
      return widget.properties.inactiveDisabledColor;
    }
    if (toggled) return widget.properties.activeColor;
    return widget.properties.inactiveColor;
  }
}

class _GazeSwitchButtonLabel extends StatelessWidget {
  const _GazeSwitchButtonLabel({required this.value, required this.color, this.opacity = 1.0, this.style});

  final bool value;
  final Color color;
  final double opacity;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: opacity,
      duration: const Duration(milliseconds: 300),
      child: Center(
        child: Container(
          color: color,
          padding: EdgeInsets.all(value ? 0 : 2),
          child: FittedBox(
            child: Text(value ? 'ON' : 'OFF', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold).merge(style)),
          ),
        ),
      ),
    );
  }
}
