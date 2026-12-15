//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/gaze_dwell_group.enum.dart';
import '../../gaze_interactive_provider.dart';
import '../target/gaze_target.dart';

/// How a [GazeButton] is triggered by a regular tap.
enum GazeButtonTapTypes {
  /// A single tap fires the button.
  single,

  /// Only a double tap fires the button.
  double,
}

/// Appearance and behavior of a [GazeButton].
class GazeButtonProperties {
  /// Creates the properties; [route] is the page the button belongs to.
  GazeButtonProperties({
    required this.route,
    this.text,
    this.icon,
    this.iconPadding,
    this.borderColor,
    this.borderWidth = 3,
    this.adaptiveForeground = false,
    this.animationDuration,
    this.dwellGroup = GazeDwellGroup.standard,
    this.maxTextLines = 1,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.gazeHitInsets = EdgeInsets.zero,
    this.innerPadding = const EdgeInsets.all(20),
    this.direction = Axis.vertical,
    this.alignment = Alignment.center,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.gazeInteractive = true,
    this.tapType = GazeButtonTapTypes.single,
    this.reselectable = false,
    this.withSound = false,
    this.activateOnPointerDown = false,
  });

  /// The route the button belongs to.
  final String route;

  /// The label, shown next to [icon] (see [direction]). Ignored when [GazeButton.child] is set.
  final Widget? text;

  /// The icon shown before [text]. Ignored when [GazeButton.child] is set.
  final Icon? icon;

  /// Padding around [icon]; `null` = a small gap towards [text] (right for a horizontal, bottom for a vertical [direction]).
  final EdgeInsets? iconPadding;

  /// Color of the border; `null` = no border. A disabled button draws it with reduced opacity.
  final Color? borderColor;

  /// Width of the border in logical pixels.
  final double borderWidth;

  /// Picks the readable text and icon color (`GazeTheme.contentOn`) for the button color; see
  /// [GazeTargetProperties.adaptiveForeground]. Children that set an explicit color keep it.
  final bool adaptiveForeground;

  /// Dwell time override of this button in ms; `null` = the dwell time of [dwellGroup] applies.
  final int? animationDuration;

  /// Which persisted dwell time applies when [animationDuration] is null.
  final GazeDwellGroup dwellGroup;

  /// Maximum number of lines of [text]; longer text is ellipsized.
  final int maxTextLines;

  /// Corner radius of the button; the snap highlight follows it.
  final BorderRadius borderRadius;

  /// Extra gaze hit area OUTSIDE the button's box, per side. Positive values grow the hit rect (negative values shrink it); the visual is
  /// unchanged. Lets a button at the screen edge end visually inside the safe area but still be gazed in the strip next to the screen edge.
  final EdgeInsets gazeHitInsets;

  /// Padding between the border and the content ([icon] and [text]); not applied to [GazeButton.child].
  final EdgeInsets innerPadding;

  /// Layout axis of [icon] and [text]: [Axis.vertical] stacks them, [Axis.horizontal] puts them side by side.
  final Axis direction;

  /// Alignment of the content within the button.
  final Alignment alignment;

  /// Alignment of [icon] and [text] along [direction].
  final MainAxisAlignment mainAxisAlignment;

  /// Alignment of [icon] and [text] across [direction].
  final CrossAxisAlignment crossAxisAlignment;

  /// Whether the snap runtime may activate the button by gaze; a button without [GazeButton.onTap] never is.
  final bool gazeInteractive;

  /// Whether [GazeButton.onTap] fires on a single or on a double tap.
  final GazeButtonTapTypes tapType;

  /// Keyboard-key style repeat: while the gaze stays on the button it fires again and again, each time after a shorter dwell (see the reselection
  /// acceleration setting of `GazeInteractiveState`).
  final bool reselectable;

  /// Plays the click sound when the button fires.
  final bool withSound;

  /// Fires the tap on pointer-down instead of pointer-up (touch, stylus and the primary mouse button; not trackpad). Only applies to enabled
  /// [GazeButtonTapTypes.single] buttons. A regular tap is cancelled when the pointer moves more than the tap slop between down and up, which
  /// loses presses when typing fast (e.g. on the on-screen keyboard). A press fired on down is not fired a second time on up; taps without a
  /// pointer press (semantics, Enter/Space) still fire.
  final bool activateOnPointerDown;
}

/// A button that is activated by gaze (dwell) or by a regular tap. Shows the text and icon of [properties], or a custom [child].
class GazeButton extends ConsumerStatefulWidget {
  /// Creates a button; [child] replaces the text and icon of [properties].
  GazeButton({super.key, required this.properties, this.child, this.color = Colors.transparent, this.disabledColor, this.onTap})
    : assert(
        (child == null || properties.text == null) && (child == null || properties.icon == null),
        'You cannot specify a child widget as well as a text or icon. The child widget replaces all previously specified properties',
      );

  /// Appearance and behavior of the button.
  final GazeButtonProperties properties;

  /// Custom content that replaces the text and icon of [properties].
  final Widget? child;

  /// Background color of the button; drawn with 30% opacity while the button is disabled. Transparent draws no background.
  final Color color;

  /// Background of the button while it is disabled ([onTap] is `null`); `null` = [color] at 30% opacity (transparent stays transparent).
  final Color? disabledColor;

  /// Called when the button is tapped or gazed at; `null` disables the button.
  final void Function()? onTap;

  @override
  ConsumerState<GazeButton> createState() => _GazeButtonState();
}

class _GazeButtonState extends ConsumerState<GazeButton> {
  // Created once and kept stable across rebuilds. GazeTarget uses
  // this as its widget key, so a stable key lets it preserve its State
  // (gaze registration) instead of being torn down and
  // re-registered every time this button rebuilds (e.g. on shift/caps toggle).
  final GlobalKey _wrappedKey = GlobalKey();

  void _handleTap() {
    // Resolve the container before the tap: the tap may dispose this widget (and with it its ref).
    final container = widget.properties.withSound ? ProviderScope.containerOf(context, listen: false) : null;
    // Tap first, the click sound is fire-and-forget and must never delay or break the action.
    widget.onTap!();
    if (container != null) unawaited(container.read(gazeInteractiveProvider).playClickSound().catchError((Object _) {}));
  }

  @override
  Widget build(BuildContext context) {
    final properties = widget.properties;
    final color = widget.color;
    final onTap = widget.onTap;
    final disabledColor = widget.disabledColor ?? (color == Colors.transparent ? color : color.withValues(alpha: 0.3));
    return GazeTarget(
      onGazed: onTap != null ? _handleTap : null,
      wrappedKey: _wrappedKey,
      wrappedWidget: _Button(properties: properties, onTap: onTap != null ? _handleTap : null, child: widget.child),
      properties: GazeTargetProperties(
        backgroundColor: onTap != null ? color : disabledColor,
        adaptiveForeground: properties.adaptiveForeground,
        route: properties.route,
        borderRadius: properties.borderRadius,
        gazeHitInsets: properties.gazeHitInsets,
        gazeInteractive: onTap != null && properties.gazeInteractive,
        durationMs: properties.animationDuration,
        dwellGroup: properties.dwellGroup,
        reselectable: properties.reselectable,
      ),
    );
  }
}

class _Button extends StatefulWidget {
  const _Button({required this.properties, required this.onTap, required this.child});

  final GazeButtonProperties properties;
  final void Function()? onTap;
  final Widget? child;

  @override
  State<_Button> createState() => _ButtonState();
}

class _ButtonState extends State<_Button> {
  // True between a pointer-down that already fired the tap and the end of that pointer sequence; InkWell.onTap is swallowed meanwhile.
  bool _firedOnPointerDown = false;

  GazeButtonProperties get properties => widget.properties;
  void Function()? get onTap => widget.onTap;

  bool get _activatesOnPointerDown => properties.activateOnPointerDown && onTap != null && properties.tapType == GazeButtonTapTypes.single;

  bool _acceptsPointer(PointerDownEvent event) => switch (event.kind) {
    PointerDeviceKind.touch || PointerDeviceKind.stylus || PointerDeviceKind.invertedStylus || PointerDeviceKind.unknown => true,
    PointerDeviceKind.mouse => event.buttons & kPrimaryMouseButton != 0,
    PointerDeviceKind.trackpad => false,
  };

  void _onPointerDown(PointerDownEvent event) {
    if (!_acceptsPointer(event)) return;
    _firedOnPointerDown = true;
    onTap?.call();
  }

  // The tap recognizer delivers InkWell.onTap synchronously in the same dispatch as the pointer-up (right after this Listener ran), so a microtask
  // runs strictly after it. Clearing there (instead of in onTap) cannot leave the flag stuck when no onTap follows: drag beyond the slop,
  // cancel, or a second finger the recognizer never tracks.
  void _onPointerEnd(PointerEvent event) {
    if (_firedOnPointerDown) scheduleMicrotask(() => _firedOnPointerDown = false);
  }

  void _onInkWellTap() {
    if (_firedOnPointerDown) {
      _firedOnPointerDown = false;
      return;
    }
    onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = properties.text != null && properties.text is Text ? (properties.text! as Text).style?.color ?? Colors.white : Colors.white;
    final disabled = onTap == null;
    final child = widget.child;
    final ink = InkWell(
      borderRadius: properties.borderRadius,
      hoverColor: textColor.withAlpha(20),
      focusColor: textColor.withAlpha(20),
      splashColor: textColor.withAlpha(60),
      highlightColor: textColor.withAlpha(20),
      splashFactory: disabled ? NoSplash.splashFactory : null,
      onTap: !disabled && properties.tapType == GazeButtonTapTypes.single ? _onInkWellTap : null,
      onDoubleTap: !disabled && properties.tapType == GazeButtonTapTypes.double ? onTap : null,
      child: child != null
          ? AnimatedContainer(duration: const Duration(milliseconds: 150), child: child)
          : AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: properties.innerPadding,
              decoration: BoxDecoration(borderRadius: properties.borderRadius, border: _getBorder()),
              child: _ButtonChild(properties: properties),
            ),
    );
    // Always a Listener (callbacks null when inactive), so enabling / disabling the button never changes the tree above the InkWell (no remount).
    final active = _activatesOnPointerDown;
    // Its own semantics node: without it the tap merges into the nearest enclosing node (a list item, a row of buttons), and platform pointers that
    // snap to accessibility elements (iOS AssistiveTouch Snap to Item) select that whole area instead of this button.
    return Semantics(
      container: true,
      child: Listener(
        onPointerDown: active ? _onPointerDown : null,
        onPointerUp: active ? _onPointerEnd : null,
        onPointerCancel: active ? _onPointerEnd : null,
        child: ink,
      ),
    );
  }

  Border? _getBorder() {
    if (properties.borderColor == null) return null;
    if (onTap == null && properties.borderColor == Colors.transparent) return Border.all(color: Colors.transparent, width: properties.borderWidth);
    if (onTap == null) return Border.all(color: properties.borderColor!.withValues(alpha: 0.3), width: properties.borderWidth);
    return Border.all(color: properties.borderColor!, width: properties.borderWidth);
  }
}

class _ButtonChild extends StatelessWidget {
  const _ButtonChild({required this.properties});

  final GazeButtonProperties properties;

  @override
  Widget build(BuildContext context) {
    final padding = properties.text == null
        ? EdgeInsets.zero
        : EdgeInsets.only(right: properties.direction == Axis.horizontal ? 10 : 0, bottom: properties.direction == Axis.vertical ? 5 : 0);
    return Align(
      alignment: properties.alignment,
      child: Flex(
        direction: properties.direction,
        mainAxisAlignment: properties.mainAxisAlignment,
        crossAxisAlignment: properties.crossAxisAlignment,
        children: [
          if (properties.icon != null) Padding(padding: properties.iconPadding ?? padding, child: properties.icon),
          if (properties.text != null)
            Flexible(
              child: DefaultTextStyle.merge(
                style: Theme.of(context).primaryTextTheme.bodyLarge?.copyWith(
                  // Adaptive: take over the foreground the gaze target merged into the DefaultTextStyle instead of forcing white.
                  color: properties.adaptiveForeground ? DefaultTextStyle.of(context).style.color : Colors.white,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: properties.maxTextLines,
                child: properties.text!,
              ),
            ),
        ],
      ),
    );
  }
}
