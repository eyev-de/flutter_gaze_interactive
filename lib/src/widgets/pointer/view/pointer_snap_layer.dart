//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../../core/gaze_pointer_style.dart';
import '../../../gaze_interactive_state.dart';
import '../../../snap/gaze_snap_view_state.dart';
import '../../snap/gaze_snap_highlight.dart';

/// The snap highlight layer of a pointer view: converts the global snap state to local coordinates. While free the ring is drawn in [ringStyle] and fades
/// like the passive pointer does ([freeOpacity]); as soon as an element is snapped the box is drawn fully visible in the host's [boxStyle], whatever dims
/// the free ring (the stream page's absolute opacity, the passive fade-out). Only the topmost library pointer view draws it
/// ([GazeInteractiveState.isSnapHighlightOwner]). Place it in a [Stack]: it fills it.
class PointerSnapLayer extends StatelessWidget {
  /// Creates the layer of the pointer view identified by [ownerKey]; [layerKey] is put on the sized box the highlight is drawn in.
  const PointerSnapLayer({
    super.key,
    required this.gazeState,
    required this.ownerKey,
    required this.layerKey,
    required this.boxStyle,
    required this.ringStyle,
    required this.freeOpacity,
    required this.showRingWhenFree,
    required this.onOwner,
  });

  /// The gaze state that provides the snap view and decides who owns the highlight.
  final GazeInteractiveState gazeState;

  /// Key of the pointer view; the highlight is drawn only while this view is the owner.
  final GlobalKey ownerKey;

  /// Key of the layer the highlight is drawn in: its render box converts the global snap coordinates to local ones.
  final GlobalKey layerKey;

  /// Style of the snapped box.
  final GazePointerStyle boxStyle;

  /// Style of the free ring.
  final GazePointerStyle ringStyle;

  /// Opacity of the layer while nothing is snapped.
  final double freeOpacity;

  /// Whether the free ring is drawn at all (the highlight itself also turns it off for a custom pointer).
  final bool showRingWhenFree;

  /// Called with the current ownership on every rebuild of the layer (diagnostics).
  final ValueChanged<bool> onOwner;

  @override
  Widget build(BuildContext context) {
    // Looked up once per build of the layer, not in the builder: there the keyed box can still be an inactive element of the previous tree.
    final box = layerKey.currentContext?.findRenderObject();
    Offset toLocal(Offset global) => box is RenderBox && box.attached && box.hasSize ? box.globalToLocal(global) : global;
    return ValueListenableBuilder<GazeSnapViewState>(
      valueListenable: gazeState.snapView,
      builder: (context, view, _) {
        final owner = gazeState.isSnapHighlightOwner(ownerKey);
        onOwner(owner);
        if (!owner) return const SizedBox.shrink();
        final target = view.targetRect;
        final localTarget = target == null ? null : toLocal(target.topLeft) & target.size;
        return Positioned.fill(
          child: AnimatedOpacity(
            opacity: target != null ? 1 : freeOpacity,
            duration: const Duration(milliseconds: 150),
            child: SizedBox.expand(
              key: layerKey,
              child: GazeSnapHighlight(
                style: target != null ? boxStyle : ringStyle,
                targetRect: localTarget,
                targetBorderRadius: view.targetBorderRadius,
                rawGaze: toLocal(view.rawGaze),
                progress: view.progress,
                fireTick: view.fireTick,
                showRingWhenFree: showRingWhenFree && !gazeState.currentPointerIsCustom,
              ),
            ),
          ),
        );
      },
    );
  }
}
