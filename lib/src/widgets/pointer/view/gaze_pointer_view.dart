//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions.dart';
import '../../../core/gaze_element_data.dart';
import '../../../core/gaze_element_type.enum.dart';
import '../../../gaze_interactive_provider.dart';
import '../../../gaze_interactive_state.dart';
import '../gaze_pointer_state.model.dart';
import '../gaze_pointer_type.enum.dart';
import 'pointer_circle.dart';
import 'pointer_history_trail.dart';
import 'pointer_snap_layer.dart';
import 'pointer_view.provider.dart';
import 'pointer_visibility.provider.dart';

/// The pointer overlay: receives the gaze of the host, draws the snap ring and highlight box (or the plain pointer while the snap is off) and
/// feeds the pointer position to the gaze layer. Add it once above the app.
class GazePointerView extends ConsumerWidget {
  /// Creates the pointer view; [state] defaults to a fresh [GazePointerState].
  GazePointerView({Key? key, GazePointerState? state, this.initialPosition = defaultInitialPosition}) : _state = state ?? GazePointerState(), super(key: key);

  /// Where the center of the pointer starts, in global coordinates, until the first gaze sample or drag arrives (mouse / touch use without
  /// an eye tracker). Kept away from the screen center, where the content usually is.
  static const Offset defaultInitialPosition = Offset(200, 200);

  /// The start position of the pointer center; see [defaultInitialPosition].
  final Offset initialPosition;

  final GazePointerState _state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Offstage keeps the view mounted and registered while the host hides the pointer (GazeInteractiveState.pointerVisible).
    return ValueListenableBuilder<bool>(
      valueListenable: ref.read(gazeInteractiveProvider).pointerVisibleListenable,
      builder: (context, visible, child) => Offstage(offstage: !visible, child: child),
      child: _PointerView(state: _state, initialPosition: initialPosition),
    );
  }
}

class _PointerView extends ConsumerStatefulWidget {
  const _PointerView({Key? key, required this.state, required this.initialPosition}) : super(key: key);

  final GazePointerState state;
  final Offset initialPosition;

  @override
  _PointerViewState createState() => _PointerViewState();
}

class _PointerViewState extends ConsumerState<_PointerView> {
  _PointerViewState();

  final _wrappedKey = GlobalKey();
  bool _isDragging = false;

  late final GazeInteractiveState _gazeState;

  /// GazePointerData
  late final gazePointerData = GazePointerData(key: _wrappedKey, onGaze: _onGazeData);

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
    if (!widget.state.canLeaveBounds) _gazeState.snap.targets.viewport = _screenRect();
    gazePointerData.onPointerMove?.call(hitPoint, Size(size, size));
  }

  Rect? _screenRect() {
    final media = MediaQuery.maybeOf(context);
    return media == null ? null : Offset.zero & media.size;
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

  bool? _lastOwner;

  void _startDrag(BuildContext context, Offset global, double size) {
    _isDragging = true;
    _callOnGazeNormalized(context, global, size);
  }

  void _endDrag() => _isDragging = false;

  /// Debug diagnostics: logs when this view gains or loses the snap highlight.
  void _logSnapOwner(bool owner) {
    if (kDebugMode && GazeInteractiveState.debugLogSnap && owner != _lastOwner) {
      _lastOwner = owner;
      debugPrint('[snap-diag] pointer view ${identityHashCode(this)} appLevel=${gazePointerData.isAppLevel} owner=$owner');
    }
  }

  /// Before the first gaze sample (or drag) the pointer sits at [GazePointerView.initialPosition], ring and drag area alike. Runs after every
  /// layout until the first gaze, so a resize or rotation keeps it inside the view; afterwards the pointer is left alone.
  void _placeInitialPointer() {
    if (!mounted || _gazeState.pointers.hasGaze) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final size = ref.read(pointerSizeProvider(type: widget.state.type));
    // The configured start, kept inside this view's area (a smaller view clamps it to its own bounds).
    final area = box.localToGlobal(Offset.zero) & box.size;
    final center = Offset(widget.initialPosition.dx.clamp(area.left, area.right), widget.initialPosition.dy.clamp(area.top, area.bottom));
    final topLeft = center - Offset(size / 2, size / 2);
    if (ref.read(pointerOffsetProvider) != topLeft) ref.read(pointerOffsetProvider.notifier).initialOffset = topLeft;
    _gazeState.snap.placeRawGaze(center);
  }

  @override
  Widget build(BuildContext context) {
    // Depending on the media size re-runs the initial placement after a resize or rotation.
    MediaQuery.maybeSizeOf(context);
    if (!_gazeState.pointers.hasGaze) SchedulerBinding.instance.addPostFrameCallback((_) => _placeInitialPointer());
    final _size = ref.watch(pointerSizeProvider(type: widget.state.type));
    final _pointerOffset = ref.watch(pointerOffsetProvider);
    final _opacity = ref.watch(pointerOpacityProvider);
    final calculatedOpacity = widget.state.absoluteOpacityValue != null ? widget.state.absoluteOpacityValue! : _opacity;
    // The style of the snap pointer: the pointer style of the settings (watched, so a settings change redraws).
    final baseStyle = ref.watch(_gazeState.pointerStyleSetting);
    // The fade of the free ring: the passive pointer's fade factor (1 while the gaze moves, faded out / dim afterwards).
    final isMoving = ref.watch(pointerIsMovingProvider);
    final alwaysVisible = ref.watch(gazePointerAlwaysVisibleProvider);
    final absolute = widget.state.absoluteOpacityValue;
    final freeOpacity = absolute != null || isMoving ? 1.0 : (alwaysVisible ? 0.2 : 0.0);
    return ListenableBuilder(
      listenable: Listenable.merge([_gazeState.snap.activeListenable, _gazeState.snap.freeRingStyle]),
      builder: (context, _) {
        // An absolute opacity of 0 builds an invisible view that only feeds the gaze (an overlay draws the box with its own layer).
        // App-level views (the app's own pointer above the navigator) always draw the snapped box, an absolute opacity of 0 only hides their ring.
        final hidden = absolute != null && absolute <= 0 && !gazePointerData.isAppLevel;
        final snap = _gazeState.snapActive;
        final drawLayer = snap && !hidden;
        gazePointerData.drawsSnapHighlight = drawLayer;
        // The absolute opacity dims the free ring only, a snapped box always uses the full style (see PointerSnapLayer).
        final ringBase = _gazeState.snap.freeRingStyle.value ?? baseStyle;
        final ringStyle = absolute != null ? ringBase.copyWith(opacity: absolute) : ringBase;
        final type = widget.state.type;
        return Stack(
          children: [
            // HISTORY POINTER
            if (type == GazePointerType.history) ...[
              PointerHistoryTrail(size: _size),
              if (drawLayer)
                PointerSnapLayer(
                  gazeState: _gazeState,
                  ownerKey: _wrappedKey,
                  boxStyle: baseStyle,
                  ringStyle: ringStyle,
                  freeOpacity: freeOpacity,
                  showRingWhenFree: false,
                  onOwner: _logSnapOwner,
                ),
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
                  child: PointerCircle(type: GazePointerType.history, size: _size),
                ),
              ),
            ],
            // PASSIVE POINTER
            if (type == GazePointerType.passive) ...[
              // Snap: the highlight layer replaces the passive circle (it draws the ring while free and morphs it into the box on an element).
              if (drawLayer)
                PointerSnapLayer(
                  gazeState: _gazeState,
                  ownerKey: _wrappedKey,
                  boxStyle: baseStyle,
                  ringStyle: ringStyle,
                  freeOpacity: freeOpacity,
                  showRingWhenFree: true,
                  onOwner: _logSnapOwner,
                ),
              Positioned(
                left: _pointerOffset.dx,
                top: _pointerOffset.dy,
                child: _PointerDragArea(
                  size: _size,
                  onDragStart: _startDrag,
                  onDragMove: _callOnGazeNormalized,
                  onDragEnd: _endDrag,
                  // Without snap the old passive pointer; with snap an invisible hit area that keeps the pointer draggable (desktop debugging).
                  child: snap
                      ? SizedBox.square(dimension: _size)
                      : AnimatedOpacity(
                          opacity: calculatedOpacity,
                          duration: const Duration(milliseconds: 150),
                          child: PointerCircle(type: type, size: _size),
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
    ref.read(gazeInteractiveProvider).onDragMove(hitPoint, origin: _wrappedKey, size);
  }
}

/// Makes its [child] draggable: a pan reports the global finger position to [onDragStart] / [onDragMove] (with the [size] of the pointer) until [onDragEnd].
/// The [BuildContext] passed to the callbacks is the one of this widget, inside the pointer view.
class _PointerDragArea extends StatelessWidget {
  const _PointerDragArea({required this.size, required this.onDragStart, required this.onDragMove, required this.onDragEnd, required this.child});

  final double size;
  final void Function(BuildContext context, Offset global, double size) onDragStart;
  final void Function(BuildContext context, Offset global, double size) onDragMove;
  final VoidCallback onDragEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {},
      onPanStart: (details) => onDragStart(context, details.globalPosition, size),
      onPanUpdate: (details) => onDragMove(context, details.globalPosition, size),
      onPanEnd: (_) => onDragEnd(),
      onPanCancel: onDragEnd,
      child: child,
    );
  }
}
