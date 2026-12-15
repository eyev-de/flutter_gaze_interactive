//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions.dart';
import '../../core/gaze_element_data.dart';
import '../../core/gaze_element_type.enum.dart';
import '../../core/gaze_scroll_zone.dart';
import '../../core/gaze_simple_notifiers.dart';
import '../../gaze_interactive_provider.dart';
import '../../theme/gaze_theme.dart';
import '../button/gaze_button.dart';

/// Visual state of a scroll arrow indicator.
enum GazeScrollableIndicatorState {
  /// Nothing to scroll in this direction; the indicator is invisible.
  hidden,

  /// Scrolling is possible in this direction; the indicator is drawn faintly.
  visible,

  /// The gaze is in the scroll area of this direction and scrolls; the indicator is emphasized.
  active;

  /// Opacity of the indicator background in this state.
  double get opacity {
    return switch (this) {
      GazeScrollableIndicatorState.hidden => 0,
      GazeScrollableIndicatorState.visible => 0.15,
      GazeScrollableIndicatorState.active => 0.5,
    };
  }

  /// The arrow color in this state.
  Color iconColor(GazeTheme theme) {
    return switch (this) {
      GazeScrollableIndicatorState.hidden => Colors.transparent,
      GazeScrollableIndicatorState.visible => theme.scrollIndicatorIcon,
      GazeScrollableIndicatorState.active => theme.scrollIndicatorActiveIcon,
    };
  }

  /// Whether the indicator is drawn at all (any state but [hidden]).
  bool get isVisible => opacity > GazeScrollableIndicatorState.hidden.opacity;
}

/// Implementation of `GazeScrollable`: registers the scroll area with the gaze layer and scrolls the controller. Use `GazeScrollable` instead.
class GazeScrollableImpl extends ConsumerStatefulWidget {
  /// Creates the implementation; [wrappedKey] is the widget key and the identity of the registered element.
  GazeScrollableImpl({
    required this.route,
    required this.child,
    required this.wrappedKey,
    required this.controller,
    required this.indicatorWidth,
    required this.indicatorHeight,
    required this.indicatorInnerPadding,
    this.axis = Axis.vertical,
  }) : super(key: wrappedKey);

  /// The route the scrollable belongs to.
  final String route;

  /// The scrollable content.
  final Widget child;

  /// Identity of the registered scroll element; also the widget key.
  final GlobalKey wrappedKey;

  /// The controller that is scrolled by gaze.
  final ScrollController controller;

  /// Width of each arrow indicator in logical pixels.
  final double indicatorWidth;

  /// Height of each arrow indicator in logical pixels.
  final double indicatorHeight;

  /// Padding between the indicator's edge and its arrow icon.
  final EdgeInsets indicatorInnerPadding;

  /// Scroll direction, see `GazeScrollable.axis`.
  final Axis axis;

  @override
  _GazeScrollableImplState createState() => _GazeScrollableImplState();
}

class _GazeScrollableImplState extends ConsumerState<GazeScrollableImpl> {
  _GazeScrollableImplState();

  bool _active = false;
  bool _animating = false;

  final _upIndicatorProvider = NotifierProvider<GazeSimpleNotifier<GazeScrollableIndicatorState>, GazeScrollableIndicatorState>(
    () => GazeSimpleNotifier(GazeScrollableIndicatorState.hidden),
  );
  final _downIndicatorProvider = NotifierProvider<GazeSimpleNotifier<GazeScrollableIndicatorState>, GazeScrollableIndicatorState>(
    () => GazeSimpleNotifier(GazeScrollableIndicatorState.hidden),
  );

  static const double scrollArea = 0.2;

  late final ValueListenable<bool> _scrollSemantics = ref.read(gazeInteractiveProvider).scrollSemanticsListenable;

  // Cached: Scrollable recreates its ScrollPosition whenever the ScrollConfiguration notifies, and that compares the physics by identity, so a new
  // behavior per build (the indicators rebuild constantly while scrolling by gaze) would break running scroll animations.
  late ScrollBehavior _behavior;
  ScrollBehavior? _behaviorSource;
  bool? _behaviorKeeps;

  late final GazeScrollableData _data = GazeScrollableData(
    key: widget.wrappedKey,
    route: widget.route,
    onGazeEnter: () => _active = true,
    onGazeLeave: () => _active = false,
  );

  @override
  void initState() {
    super.initState();
    ref.read(gazeInteractiveProvider).register(_data);
    widget.controller.addListener(_scrollListener);
    _scrollSemantics.addListener(_scrollSemanticsChanged);
    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      try {
        if (mounted && widget.controller.hasClients && widget.controller.position.extentAfter > 0) {
          final _downIndicatorState = ref.read(_downIndicatorProvider);
          if (!_downIndicatorState.isVisible) {
            ref.read(_downIndicatorProvider.notifier).set(GazeScrollableIndicatorState.visible);
          }
        }
      } catch (_) {}
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateBehavior();
  }

  @override
  void dispose() {
    _scrollSemantics.removeListener(_scrollSemanticsChanged);
    super.dispose();
  }

  void _scrollSemanticsChanged() {
    if (!mounted) return;
    setState(_updateBehavior);
    // The Scrollable recreates its ScrollPosition for the new physics; the position only gets its dimensions in the next layout, which does not
    // notify, so the scroll semantics (built without dimensions) would stay incomplete until the next scroll. Refresh them after that layout.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.findRenderObject()?.visitChildren(_markSemanticsDirty);
    });
  }

  void _markSemanticsDirty(RenderObject object) {
    object
      ..markNeedsSemanticsUpdate()
      ..visitChildren(_markSemanticsDirty);
  }

  // Only called when a dependency (the inherited behavior, the theme) or the flag changed, never per build, see [_behavior]. Both variants are
  // copyWith wrappers on purpose: the base ScrollBehavior.shouldNotify is always false, so switching from the wrapper back to the plain inherited
  // behavior would not notify the Scrollable, whereas wrapper against wrapper compares the physics.
  void _updateBehavior() {
    final inherited = ScrollConfiguration.of(context);
    final keep = _scrollSemantics.value;
    // Any dependency change (a theme update, e.g. a new pointer style) lands here: keep the cached behavior unless its inputs really changed, as a new
    // one would make the Scrollable recreate its position (and its semantics) for nothing.
    if (identical(inherited, _behaviorSource) && keep == _behaviorKeeps) return;
    _behaviorSource = inherited;
    _behaviorKeeps = keep;
    _behavior = keep ? inherited.copyWith() : inherited.copyWith(physics: _NoImplicitScrollPhysics(parent: inherited.getScrollPhysics(context)));
  }

  @override
  void activate() {
    super.activate();
    // deactivate() unregistered: a GlobalKey reparenting (deactivate + activate within one frame) keeps this State alive, so register again.
    // register() is idempotent per key.
    ref.read(gazeInteractiveProvider).register(_data);
    widget.controller.removeListener(_scrollListener);
    widget.controller.addListener(_scrollListener);
  }

  @override
  void deactivate() {
    ref.read(gazeInteractiveProvider).unregister(key: widget.wrappedKey, type: GazeElementType.scrollable);
    widget.controller.removeListener(_scrollListener);
    super.deactivate();
  }

  void _scrollListener() {
    if (!widget.controller.hasClients || !mounted) return;
    final _upIndicatorState = ref.read(_upIndicatorProvider);
    final _downIndicatorState = ref.read(_downIndicatorProvider);

    if (widget.controller.position.atEdge) {
      if (widget.controller.position.pixels == 0) {
        if (_upIndicatorState.isVisible) {
          ref.read(_upIndicatorProvider.notifier).set(GazeScrollableIndicatorState.hidden);
        }
      } else {
        if (_downIndicatorState.isVisible) {
          ref.read(_downIndicatorProvider.notifier).set(GazeScrollableIndicatorState.hidden);
        }
      }
    } else {
      if (!_upIndicatorState.isVisible) {
        ref.read(_upIndicatorProvider.notifier).set(GazeScrollableIndicatorState.visible);
      }
      if (!_downIndicatorState.isVisible) {
        ref.read(_downIndicatorProvider.notifier).set(GazeScrollableIndicatorState.visible);
      }
    }
    if (widget.controller.position.extentBefore == 0.0 && widget.controller.position.extentAfter == 0.0) {
      if (_downIndicatorState != GazeScrollableIndicatorState.hidden || _upIndicatorState != GazeScrollableIndicatorState.hidden) {
        ref.read(_downIndicatorProvider.notifier).set(GazeScrollableIndicatorState.hidden);
        ref.read(_upIndicatorProvider.notifier).set(GazeScrollableIndicatorState.hidden);
      }
    }
  }

  // If rect and active are not null the call was made by MouseRegion
  // If there is no area to scroll this will return and hide the indicators
  Future<void> _listener(Rect rect, {bool? active}) async {
    final _localActive = active ?? _active;
    if (!mounted || !_localActive || _animating || !widget.controller.hasClients) return;
    final _upIndicatorState = ref.read(_upIndicatorProvider);
    final _downIndicatorState = ref.read(_downIndicatorProvider);
    if (widget.controller.position.maxScrollExtent == 0) {
      if (_downIndicatorState != GazeScrollableIndicatorState.hidden || _upIndicatorState != GazeScrollableIndicatorState.hidden) {
        ref.read(_downIndicatorProvider.notifier).set(GazeScrollableIndicatorState.hidden);
        ref.read(_upIndicatorProvider.notifier).set(GazeScrollableIndicatorState.hidden);
      }
      return;
    }
    await _calculate(rect);
  }

  Future<void> _calculate(Rect rect) async {
    final bounds = widget.wrappedKey.globalPaintBounds;
    if (bounds == null) return;
    // the areas at the start (top / left) and the end (bottom / right) of the scroll direction
    final tempBack = GazeScrollZone.start(bounds, widget.axis, scrollArea);
    final tempForward = GazeScrollZone.end(bounds, widget.axis, scrollArea);
    final double maxScrollSpeed = ref.read(ref.read(gazeInteractiveProvider).scrollFactor);
    final _upIndicatorState = ref.read(_upIndicatorProvider);
    final _downIndicatorState = ref.read(_downIndicatorProvider);
    if (tempBack.overlaps(rect)) {
      // In top / left area
      if (widget.controller.offset == 0) return;
      if (_downIndicatorState != GazeScrollableIndicatorState.visible || _upIndicatorState != GazeScrollableIndicatorState.active) {
        ref.read(_downIndicatorProvider.notifier).set(GazeScrollableIndicatorState.visible);
        ref.read(_upIndicatorProvider.notifier).set(GazeScrollableIndicatorState.active);
      }
      final double factor = tempBack.speed(rect, maxScrollSpeed);
      // calculate new scrolling offset
      final double offset = widget.controller.offset - factor < 0 ? 0 : widget.controller.offset - factor;
      _animating = true;
      await widget.controller.position.animateTo(offset, duration: const Duration(milliseconds: 60), curve: Curves.ease);
      _animating = false;
    } else if (tempForward.overlaps(rect)) {
      // In bottom / right area;
      if (widget.controller.position.atEdge && widget.controller.position.pixels > 0) return;
      if (_downIndicatorState != GazeScrollableIndicatorState.active || _upIndicatorState != GazeScrollableIndicatorState.visible) {
        ref.read(_downIndicatorProvider.notifier).set(GazeScrollableIndicatorState.active);
        ref.read(_upIndicatorProvider.notifier).set(GazeScrollableIndicatorState.visible);
      }
      final double factor = tempForward.speed(rect, maxScrollSpeed);
      // calculate new scrolling offset
      final double offset = widget.controller.offset + factor > widget.controller.position.maxScrollExtent
          ? widget.controller.position.maxScrollExtent
          : widget.controller.offset + factor;
      _animating = true;
      await widget.controller.position.animateTo(offset, duration: const Duration(milliseconds: 60), curve: Curves.ease);
      _animating = false;
    }
    // Hides the indicators if they are at the edge at the end of scrolling
    _scrollListener();
  }

  @override
  Widget build(BuildContext context) {
    final upIndicatorState = ref.watch(_upIndicatorProvider);
    final downIndicatorState = ref.watch(_downIndicatorProvider);
    final size = Size(widget.indicatorWidth, widget.indicatorHeight);
    ref.listen(ref.read(gazeInteractiveProvider).currentRectStateProvider, (_, next) => _listener(next));
    return MouseRegion(
      onHover: (event) {
        if (!_active) {
          final rect = Rect.fromCenter(center: event.position, width: 10, height: 10);
          _listener(rect, active: true);
        }
      },
      child: Stack(
        alignment: AlignmentDirectional.topCenter,
        children: [
          // Always present, so toggling the flag never changes the tree structure (which would remount the child and lose the scroll position).
          ScrollConfiguration(behavior: _behavior, child: widget.child),
          Align(
            alignment: widget.axis == Axis.vertical ? Alignment.bottomCenter : Alignment.centerRight,
            child: _ArrowButton(
              size: size,
              type: widget.axis == Axis.vertical ? ArrowButtonType.down : ArrowButtonType.right,
              state: downIndicatorState,
              route: widget.route,
              padding: widget.indicatorInnerPadding,
            ),
          ),
          Align(
            alignment: widget.axis == Axis.vertical ? Alignment.topCenter : Alignment.centerLeft,
            child: _ArrowButton(
              size: size,
              type: widget.axis == Axis.vertical ? ArrowButtonType.up : ArrowButtonType.left,
              state: upIndicatorState,
              route: widget.route,
              padding: widget.indicatorInnerPadding,
            ),
          ),
        ],
      ),
    );
  }
}

/// Scroll physics that report no implicit scrolling, so the platform does not describe the scroll view as one scrollable element (see
/// `GazeInteractiveState.scrollSemantics`). Everything else is delegated to the parent physics.
class _NoImplicitScrollPhysics extends ScrollPhysics {
  const _NoImplicitScrollPhysics({super.parent});

  @override
  _NoImplicitScrollPhysics applyTo(ScrollPhysics? ancestor) => _NoImplicitScrollPhysics(parent: buildParent(ancestor));

  @override
  bool get allowImplicitScrolling => false;
}

/// Position of a scroll arrow indicator; determines its icon and rounded corners.
enum ArrowButtonType {
  /// At the start edge of a vertical scrollable.
  up,

  /// At the end edge of a vertical scrollable.
  down,

  /// At the start edge of a horizontal scrollable.
  left,

  /// At the end edge of a horizontal scrollable.
  right;

  /// The arrow icon pointing in this direction.
  IconData get icon => switch (this) {
    ArrowButtonType.up => Icons.arrow_upward,
    ArrowButtonType.down => Icons.arrow_downward,
    ArrowButtonType.left => Icons.arrow_back,
    ArrowButtonType.right => Icons.arrow_forward,
  };

  /// Corner radius of the indicator, rounded away from the edge the arrow sits on.
  BorderRadius get borderRadius {
    return switch (this) {
      ArrowButtonType.up => const BorderRadius.only(bottomLeft: Radius.circular(100), bottomRight: Radius.circular(100)),
      ArrowButtonType.down => const BorderRadius.only(topLeft: Radius.circular(100), topRight: Radius.circular(100)),
      ArrowButtonType.left => const BorderRadius.only(topRight: Radius.circular(100), bottomRight: Radius.circular(100)),
      ArrowButtonType.right => const BorderRadius.only(topLeft: Radius.circular(100), bottomLeft: Radius.circular(100)),
    };
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.route, required this.type, required this.size, required this.state, required this.padding});

  final String route;
  final ArrowButtonType type;
  final Size size;
  final GazeScrollableIndicatorState state;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = GazeTheme.of(context);
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: state.isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 150),
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: GazeButton(
            // onTap must be specified here -> displayed button not as disabled
            onTap: () {},
            color: theme.scrollIndicator.withValues(alpha: state.opacity),
            properties: GazeButtonProperties(
              direction: Axis.horizontal,
              route: route,
              gazeInteractive: false,
              innerPadding: padding,
              icon: Icon(type.icon, color: state.iconColor(theme)),
              borderRadius: type.borderRadius,
            ),
          ),
        ),
      ),
    );
  }
}
