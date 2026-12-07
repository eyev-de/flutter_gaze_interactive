//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dwell_group.dart';
import '../../core/element_data.dart';
import '../../core/element_type.dart';
import '../../core/gaze_bounds_reporter.dart';
import '../../gaze_interactive_provider.dart';

/// How a [GazeTarget] registers and looks.
class GazeTargetProperties {
  /// Creates the properties; [route] is the page the target belongs to.
  GazeTargetProperties({
    required this.route,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.gazeHitInsets = EdgeInsets.zero,
    this.backgroundColor,
    this.adaptiveForeground = false,
    this.durationMs,
    this.dwellGroup = GazeDwellGroup.standard,
    this.gazeInteractive = true,
    this.reselectable = false,
  });

  /// The route the target belongs to.
  final String route;

  /// Corner radius of the static background; the snap highlight follows it.
  final BorderRadius borderRadius;

  /// Extra gaze hit area outside the element's box, per side (see `GazeButtonProperties.gazeHitInsets`). The visual is unchanged.
  final EdgeInsets gazeHitInsets;

  /// Static background, painted as a [Material] with [borderRadius]. `null` = the wrapped widget paints its own background.
  final Color? backgroundColor;

  /// Picks a readable text and icon color (white on dark, dark on bright) for [backgroundColor] and provides it through [DefaultTextStyle] and
  /// [IconTheme], so children that set an explicit color keep it. A translucent background is composited over the theme's surface color first.
  final bool adaptiveForeground;

  /// Dwell time override of this element in ms; `null` = the dwell time of [dwellGroup] applies.
  final int? durationMs;

  /// Which persisted dwell time applies when [durationMs] is null.
  final GazeDwellGroup dwellGroup;

  /// Whether the snap runtime may activate this element at all.
  final bool gazeInteractive;

  /// Keyboard-key style repeat: the element fires again and again while the gaze stays on it, each time after a shorter dwell.
  final bool reselectable;
}

/// Registers its [wrappedWidget] as a snap target (a gaze selectable): the snap runtime of `GazeInteractiveState` snaps onto it and calls [onGazed] once
/// the dwell completed. Paints the static [GazeTargetProperties.backgroundColor]; the dwell feedback is the snap highlight drawn by the pointer view,
/// not by the element.
class GazeTarget extends ConsumerStatefulWidget {
  /// Creates a target around [wrappedWidget]; [wrappedKey] is the widget key and the identity of the registered element.
  GazeTarget({required this.wrappedKey, required this.properties, required this.wrappedWidget, this.onGazed}) : super(key: wrappedKey);

  /// How the target registers and looks.
  final GazeTargetProperties properties;

  /// Identity of the registered element; keep it stable across rebuilds so the registration survives.
  final GlobalKey wrappedKey;

  /// The widget that becomes the snap target.
  final Widget wrappedWidget;

  /// Called when a gaze selection completed or an external driver activates the target; `null` = nothing happens.
  final void Function()? onGazed;

  @override
  _GazeTargetState createState() => _GazeTargetState();
}

class _GazeTargetState extends ConsumerState<GazeTarget> {
  _GazeTargetState();

  @override
  void initState() {
    super.initState();
    _register();
  }

  @override
  void didUpdateWidget(covariant GazeTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.properties.durationMs != widget.properties.durationMs ||
        oldWidget.properties.dwellGroup != widget.properties.dwellGroup ||
        oldWidget.properties.reselectable != widget.properties.reselectable ||
        oldWidget.properties.borderRadius != widget.properties.borderRadius ||
        oldWidget.properties.route != widget.properties.route) {
      // The registered element data carries these as final fields: re-register it with the new values.
      final state = ref.read(gazeInteractiveProvider);
      final bounds = _data.cachedBounds;
      state.unregister(key: widget.wrappedKey, type: GazeElementType.selectable);
      _data = _createData()..cachedBounds = bounds;
      _register();
    }
  }

  @override
  Widget build(BuildContext context) {
    // A single-child Stack on purpose: it hands the child LOOSE constraints, which is the layout every wrapped widget was built against.
    return GazeBoundsReporter(
      onBounds: (rect) => _data.cachedBounds = rect,
      child: Stack(children: [_wrappedWidget()]),
    );
  }

  Widget _wrappedWidget() {
    final background = widget.properties.backgroundColor;
    if (background == null) return widget.wrappedWidget;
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
  }

  /// Readable foreground for [background]: a translucent background is composited over the theme's surface color first (what the user actually
  /// sees), then a dark background gets white and a bright one the theme's `onPrimary` (when that is dark itself) or black. A hard switch on the
  /// estimated brightness, so it depends on the color only and does not flicker.
  Color _adaptiveForeground(BuildContext context, Color background) {
    final scheme = Theme.of(context).colorScheme;
    var effective = background;
    if (effective.a < 1) effective = Color.alphaBlend(effective, scheme.surface);
    if (ThemeData.estimateBrightnessForColor(effective) == Brightness.dark) return Colors.white;
    return ThemeData.estimateBrightnessForColor(scheme.onPrimary) == Brightness.dark ? scheme.onPrimary : Colors.black;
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

  // Created once so the GazeBoundsReporter can push fresh bounds into the same
  // object that is registered with the snap runtime and the hit-test list.
  late GazeSelectableData _data = _createData();

  GazeSelectableData _createData() => GazeSelectableData(
    key: widget.wrappedKey,
    route: widget.properties.route,
    dwellMs: widget.properties.durationMs,
    dwellGroup: widget.properties.dwellGroup,
    reselectable: widget.properties.reselectable,
    visualBorderRadius: widget.properties.borderRadius,
  );

  void _register() {
    // Fires the same tap a completed gaze selection would. The snap runtime and external drivers (e.g. an external snap host) call it; the
    // snap runtime only does so for gaze-interactive elements.
    _data.onActivate = () => widget.onGazed?.call();
    ref.read(gazeInteractiveProvider).register(_data);
  }
}
