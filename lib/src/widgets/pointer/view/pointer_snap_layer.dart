//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../../core/gaze_pointer_style.dart';
import '../../../gaze_interactive_state.dart';
import '../../../snap/gaze_snap_view_state.dart';
import '../../snap/gaze_global_space.dart';
import '../../snap/gaze_snap_highlight.dart';

/// The snap highlight layer of a pointer view: draws the global snap state in a [GazeGlobalSpace], which converts it to local coordinates while painting,
/// so the highlight always matches the current layout (no render box is read during build). While free the ring is drawn in [ringStyle] and fades
/// like the passive pointer does ([freeOpacity]); as soon as an element is snapped the box is drawn fully visible in the host's [boxStyle], whatever dims
/// the free ring (the stream page's absolute opacity, the passive fade-out). Only the topmost library pointer view draws it
/// (`GazePointerRegistry.isSnapHighlightOwner`). Place it in a [Stack]: it fills it.
class PointerSnapLayer extends StatelessWidget {
  /// Creates the layer of the pointer view identified by [ownerKey].
  const PointerSnapLayer({
    super.key,
    required this.gazeState,
    required this.ownerKey,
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
    return ValueListenableBuilder<GazeSnapViewState>(
      valueListenable: gazeState.snapView,
      builder: (context, view, _) {
        final owner = gazeState.pointers.isSnapHighlightOwner(ownerKey);
        onOwner(owner);
        if (!owner) return const SizedBox.shrink();
        final target = view.targetRect;
        // The global space sits above the opacity, a repaint boundary: its conversion is repainted together with this layer, not cached below it.
        return Positioned.fill(
          child: GazeGlobalSpace(
            child: AnimatedOpacity(
              opacity: target != null ? 1 : freeOpacity,
              duration: const Duration(milliseconds: 150),
              child: GazeSnapHighlight(
                style: target != null ? boxStyle : ringStyle,
                targetRect: target,
                targetBorderRadius: view.targetBorderRadius,
                rawGaze: view.rawGaze,
                progress: view.progress,
                fireTick: view.fireTick,
                showRingWhenFree: showRingWhenFree && !gazeState.pointers.currentIsCustom,
              ),
            ),
          ),
        );
      },
    );
  }
}
