//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/element_data.dart';
import '../../../core/element_type.dart';
import '../../../core/extensions.dart';
import '../../../core/gaze_pointer_style.dart';
import '../../../snap/gaze_in_app_snap.dart' show GazeSnapViewState;
import '../../../state.dart';
import '../../snap/gaze_snap_highlight.dart';
import '../pointer_state.model.dart';
import '../pointer_type.enum.dart';
import 'pointer_circle.dart';
import 'pointer_view.provider.dart';

class GazePointerView extends ConsumerWidget {
  GazePointerView({Key? key, GazePointerState? state}) : _state = state ?? GazePointerState(), super(key: key);

  final GazePointerState _state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // if (_state.type == GazePointerType.passive) return _PointerPassiveView(state: _state);
    return _PointerView(state: _state);
  }
}

class _PointerView extends ConsumerStatefulWidget {
  const _PointerView({Key? key, required this.state}) : super(key: key);

  final GazePointerState state;

  @override
  _PointerViewState createState() => _PointerViewState();
}

class _PointerViewState extends ConsumerState<_PointerView> with TickerProviderStateMixin {
  _PointerViewState();

  final _wrappedKey = GlobalKey();
  bool _isDragging = false;

  /// Last point used for hit-testing (gaze clamped to the screen). The fixation action fires here, so a click lands where the element
  /// was found, even at the screen edge where the drawn pointer is clamped further inside.
  Offset? _lastHitPoint;
  late final GazeInteractiveState _gazeState;

  /// GazePointerData
  late final gazePointerData = GazePointerData(key: _wrappedKey, onGaze: _onGazeData, onFixation: _onFixation);

  // on moving -> updated gaze data
  void _onGazeData(Offset gaze) {
    // ignore moving when dragging
    if (_isDragging) return;
    if (!mounted) return;
    // Apply the position synchronously. Updating pointerOffsetProvider marks
    // listening widgets dirty, which schedules a frame on its own. Wrapping
    // this in addPostFrameCallback caused the pointer to lag whenever no
    // other animation was driving the frame loop: callbacks queued up and
    // were released in bursts only when something else dirtied the tree.
    ref.read(pointerIsMovingProvider.notifier).move();
    final size = ref.read(pointerSizeProvider(type: widget.state.type));
    final pos = gaze - Offset(size / 2, size / 2);
    final clamped = widget.state.canLeaveBounds ? pos : context.validateGazePointer(offset: pos, size: size);
    ref.read(pointerOffsetProvider.notifier).update(offset: clamped);
    // The drawn pointer is clamped so that it stays fully on screen, but the hit-test point only to the screen itself: otherwise it
    // could never get closer than size / 2 to an edge and targets in the corners (e.g. an exit button) were unreachable.
    final hitPoint = widget.state.canLeaveBounds ? gaze : context.clampGazePointToScreen(gaze);
    _lastHitPoint = hitPoint;
    if (!widget.state.canLeaveBounds) _gazeState.snapViewport = _screenRect();
    gazePointerData.onPointerMove?.call(hitPoint, Size(size, size));
    if (widget.state.type == GazePointerType.active && _leftFixationRadius(gaze)) {
      ref.read(pointerAnimationControllerProvider(vsync: this)).reset();
    }
  }

  Rect? _screenRect() {
    final media = MediaQuery.maybeOf(context);
    return media == null ? null : Offset.zero & media.size;
  }

  // on fixation -> user focuses on one point
  void _onFixation() {
    if (!mounted || widget.state.type != GazePointerType.active) return;
    if (ref.read(pointerAnimationControllerProvider(vsync: this)).isAnimating) return;
    ref.read(pointerFixationPointProvider.notifier).point = ref.read(pointerOffsetProvider);
    ref.read(pointerAnimationControllerProvider(vsync: this)).forward();
  }

  @override
  void initState() {
    super.initState();
    // Cache the reference to avoid accessing ref after dispose
    _gazeState = ref.read(gazeInteractiveProvider);
    // fade out gaze pointer
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (mounted) ref.read(pointerIsMovingProvider.notifier).move();
    });
    // gaze pointer type is active -> animate fixation
    ref.read(pointerAnimationProvider(vsync: this));
    ref.read(pointerAnimationControllerProvider(vsync: this)).addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) ref.read(pointerAnimationControllerProvider(vsync: this)).reset();
        final _pointerOffset = ref.read(pointerOffsetProvider);
        final _size = ref.read(pointerSizeProvider(type: widget.state.type));
        widget.state.onAction?.call(_lastHitPoint ?? _pointerOffset + Offset(_size / 2, _size / 2));
      }
    });
    gazePointerData.onIdle = () {
      if (!mounted) return;
      ref.read(pointerAnimationControllerProvider(vsync: this)).reset();
    };
    _gazeState.register(gazePointerData);
  }

  ModalRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    gazePointerData.isOnActiveRoute = () => _route?.isActive ?? true;
    gazePointerData.isAppLevel = _route == null;
  }

  @override
  void dispose() {
    // Unregister using cached reference (safe to use after dispose)
    _gazeState.unregister(key: _wrappedKey, type: GazeElementType.pointer);
    super.dispose();
  }

  /// Key of the layer the snap highlight is drawn in: converts the global snap coordinates to this view's local ones.
  final _snapLayerKey = GlobalKey();
  bool? _lastOwner;

  GestureDetector _gestures(BuildContext context, {required double size, required Widget child}) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {},
      onTapDown: (details) {
        if (mounted && kDebugMode) {
          ref.read(gazeInteractiveProvider).onFixation();
        }
      },
      onTapUp: (details) {
        if (kDebugMode && widget.state.type == GazePointerType.active) {
          final controller = ref.read(pointerAnimationControllerProvider(vsync: this));
          if (!controller.isAnimating) controller.forward();
        }
      },
      onPanStart: (details) {
        _isDragging = true;
        _callOnGazeNormalized(context, details.globalPosition, size);
      },
      onPanUpdate: (details) {
        _callOnGazeNormalized(context, details.globalPosition, size);
      },
      onPanEnd: (_) => _isDragging = false,
      onPanCancel: () => _isDragging = false,
      child: child,
    );
  }

  /// The snap highlight layer: converts the global snap state to local coordinates. While free the ring is drawn in [ringStyle] and fades like the
  /// passive pointer does ([freeOpacity]); as soon as an element is snapped the box is drawn fully visible in the host's [boxStyle], whatever dims the
  /// free ring (the stream page's absolute opacity, the passive fade-out). Only the topmost library pointer view draws it ([GazeInteractiveState.isSnapHighlightOwner]).
  Widget _snapLayer({required GazePointerStyle boxStyle, required GazePointerStyle ringStyle, required double freeOpacity, required bool showRingWhenFree}) {
    final box = _snapLayerKey.currentContext?.findRenderObject();
    Offset toLocal(Offset global) => box is RenderBox && box.attached && box.hasSize ? box.globalToLocal(global) : global;
    return ValueListenableBuilder<GazeSnapViewState>(
      valueListenable: _gazeState.snapView,
      builder: (context, view, _) {
        final owner = _gazeState.isSnapHighlightOwner(_wrappedKey);
        if (kDebugMode && GazeInteractiveState.debugLogSnap && owner != _lastOwner) {
          _lastOwner = owner;
          debugPrint('[snap-diag] pointer view ${identityHashCode(this)} appLevel=${gazePointerData.isAppLevel} owner=$owner');
        }
        if (!owner) return const SizedBox.shrink();
        final target = view.targetRect;
        final localTarget = target == null ? null : toLocal(target.topLeft) & target.size;
        return Positioned.fill(
          child: AnimatedOpacity(
            opacity: target != null ? 1 : freeOpacity,
            duration: const Duration(milliseconds: 150),
            child: SizedBox.expand(
              key: _snapLayerKey,
              child: GazeSnapHighlight(
                style: target != null ? boxStyle : ringStyle,
                targetRect: localTarget,
                targetBorderRadius: view.targetBorderRadius,
                rawGaze: toLocal(view.rawGaze),
                progress: view.progress,
                fireTick: view.fireTick,
                showRingWhenFree: showRingWhenFree && !_gazeState.currentPointerIsCustom,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final _size = ref.watch(pointerSizeProvider(type: widget.state.type));
    final _pointerOffset = ref.watch(pointerOffsetProvider);
    final _opacity = ref.watch(pointerOpacityProvider);
    final calculatedOpacity = widget.state.absoluteOpacityValue != null ? widget.state.absoluteOpacityValue! : _opacity;
    ref.watch(pointerAnimationControllerProvider(vsync: this));
    final _animation = ref.watch(pointerAnimationProvider(vsync: this));
    // The style of the snap pointer: the host's, else derived from the pointer settings (watched, so a settings change redraws).
    final derivedStyle = GazePointerStyle(
      colorArgb: ref.watch(pointerColorProvider(type: GazePointerType.passive)).toARGB32(),
      size: ref.watch(pointerSizeProvider(type: GazePointerType.passive)),
      opacity: ref.watch(_gazeState.pointerOpacity),
    );
    // The fade of the free ring: the passive pointer's fade factor (1 while the gaze moves, faded out / dim afterwards).
    final isMoving = ref.watch(pointerIsMovingProvider);
    final alwaysVisible = ref.watch(gazePointerAlwaysVisibleProvider);
    final absolute = widget.state.absoluteOpacityValue;
    final freeOpacity = absolute != null || isMoving ? 1.0 : (alwaysVisible ? 0.2 : 0.0);
    return ListenableBuilder(
      listenable: Listenable.merge([_gazeState.snapActiveListenable, _gazeState.pointerStyleListenable, _gazeState.freeRingStyleListenable]),
      builder: (context, _) {
        // An absolute opacity of 0 builds an invisible view that only feeds the gaze (the Skyle overlay engines draw the box with their own layer).
        // App-level views (the app's own pointer above the navigator) always draw the snapped box, an absolute opacity of 0 only hides their ring.
        final hidden = absolute != null && absolute <= 0 && !gazePointerData.isAppLevel;
        final snap = _gazeState.snapActive;
        final drawLayer = snap && !hidden;
        gazePointerData.drawsSnapHighlight = drawLayer;
        final baseStyle = _gazeState.pointerStyleListenable.value ?? derivedStyle;
        // The absolute opacity dims the free ring only, a snapped box always uses the full style (see _snapLayer).
        final ringBase = _gazeState.freeRingStyleListenable.value ?? baseStyle;
        final ringStyle = absolute != null ? ringBase.copyWith(opacity: absolute) : ringBase;
        final type = widget.state.type;
        return Stack(
          children: [
            // HISTORY POINTER
            if (type == GazePointerType.history) ...[
              _PointerHistory(size: _size),
              if (drawLayer) _snapLayer(boxStyle: baseStyle, ringStyle: ringStyle, freeOpacity: freeOpacity, showRingWhenFree: false),
              // history pointer on top of faded out pointers - draggable
              Positioned(
                left: _pointerOffset.dx,
                top: _pointerOffset.dy,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onPanStart: (details) {
                    _isDragging = true;
                    _callOnGazeNormalized(context, details.globalPosition, _size);
                  },
                  onPanUpdate: (details) {
                    _callOnGazeNormalized(context, details.globalPosition, _size);
                  },
                  onPanEnd: (_) => _isDragging = false,
                  onPanCancel: () => _isDragging = false,
                  child: PointerCircle(type: GazePointerType.history, size: _size, animation: _animation),
                ),
              ),
            ],
            // ACTIVE POINTER: the fixation ring stays, the snap box (if any) is drawn under it
            if (type == GazePointerType.active) ...[
              if (drawLayer) _snapLayer(boxStyle: baseStyle, ringStyle: ringStyle, freeOpacity: freeOpacity, showRingWhenFree: false),
              Positioned(
                left: _pointerOffset.dx,
                top: _pointerOffset.dy,
                child: Builder(
                  builder: (context) => _gestures(
                    context,
                    size: _size,
                    child: AnimatedOpacity(
                      opacity: calculatedOpacity,
                      duration: const Duration(milliseconds: 150),
                      child: PointerCircle(type: type, size: _size, animation: _animation),
                    ),
                  ),
                ),
              ),
            ],
            // PASSIVE POINTER
            if (type == GazePointerType.passive) ...[
              // Snap: the highlight layer replaces the passive circle (it draws the ring while free and morphs it into the box on an element).
              if (drawLayer) _snapLayer(boxStyle: baseStyle, ringStyle: ringStyle, freeOpacity: freeOpacity, showRingWhenFree: true),
              Positioned(
                left: _pointerOffset.dx,
                top: _pointerOffset.dy,
                child: Builder(
                  builder: (context) => _gestures(
                    context,
                    size: _size,
                    // Without snap the old passive pointer; with snap an invisible hit area that keeps the pointer draggable (desktop debugging).
                    child: snap
                        ? SizedBox.square(dimension: _size)
                        : AnimatedOpacity(
                            opacity: calculatedOpacity,
                            duration: const Duration(milliseconds: 150),
                            child: PointerCircle(type: type, size: _size, animation: _animation),
                          ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  void _callOnGazeNormalized(BuildContext context, Offset global, double size) {
    final center = global;
    final topLeft = center - Offset(size / 2, size / 2);
    final clampedTopLeft = context.validateGazePointer(offset: topLeft, size: size);
    ref.read(pointerOffsetProvider.notifier).update(offset: clampedTopLeft);
    // Same split as in _onGazeData: draw the pointer inside the screen, hit-test the point clamped to the screen only.
    final hitPoint = widget.state.canLeaveBounds ? center : context.clampGazePointToScreen(center);
    _lastHitPoint = hitPoint;
    ref.read(gazeInteractiveProvider).onDragMove(hitPoint, origin: _wrappedKey, size);
  }

  bool _leftFixationRadius(Offset gaze) {
    final _fixationPoint = ref.read(pointerFixationPointProvider);
    final _fixationRadius = ref.read(pointerFixationRadiusProvider);
    return (gaze - _fixationPoint).distanceSquared > pow(_fixationRadius, 2);
  }
}

/// Widget to show pointer history with fade out animation
class _PointerHistory extends ConsumerWidget {
  const _PointerHistory({required this.size});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final _pointerHistory = ref.watch(pointerHistoryProvider);
    return Stack(
      children: [
        ..._pointerHistory.toList().mapIndexed((element, index) {
          return Positioned(
            left: element.$2.dx,
            top: element.$2.dy,
            child: TweenAnimationBuilder<double>(
              key: element.$1,
              tween: Tween(begin: 1, end: 0),
              duration: const Duration(seconds: 1),
              builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
              onEnd: () {
                if (_pointerHistory.isEmpty) return;
                if (index != _pointerHistory.length - 1) return;
                // Ensure that the last item is removed after fading out
                Future.delayed(const Duration(seconds: 1), _pointerHistory.removeLast);
              },
              child: PointerCircle(type: GazePointerType.history, size: size),
            ),
          );
        }),
      ],
    );
  }
}
