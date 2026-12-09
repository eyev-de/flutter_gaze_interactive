//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'gaze_interactive_provider.dart';
import 'gaze_interactive_state.dart';

/// Wraps the app and provides [state] to every gaze widget below it. Add it once above the `MaterialApp`.
class GazeContext extends StatelessWidget {
  /// Creates the context for [state].
  const GazeContext({super.key, required this.child, required this.state});

  /// The app.
  final Widget child;

  /// The gaze state of the host.
  final GazeInteractiveState state;

  @override
  Widget build(BuildContext context) => ProviderScope(
    overrides: [gazeInteractiveProvider.overrideWithValue(state)],
    child: _GazeContext(state: state, child: child),
  );
}

class _GazeContext extends ConsumerStatefulWidget {
  const _GazeContext({required this.child, required this.state});
  final Widget child;
  final GazeInteractiveState state;

  @override
  _GazeContextState createState() => _GazeContextState();
}

class _GazeContextState extends ConsumerState<_GazeContext> {
  @override
  void initState() {
    super.initState();
    widget.state.bindRef(() => ref);
  }

  @override
  void dispose() {
    widget.state.unbindRef();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(widget.state.activeStateProvider, (prev, next) {
        if (!next) {
          widget.state.snap.reset();
          // When becoming inactive, call leave callbacks but don't clear the list -> allows views to be re-entered automatically when active again
          for (final view in widget.state.currentGazeViews) {
            view.onGazeLeave?.call();
          }
        } else if (prev != null && !prev && next) {
          // When becoming active again, trigger re-entry for views that were active -> next onGaze event will re-populate _currentGazeViews via onPointerMove
        }
      })
      ..listen(widget.state.currentRouteStateProvider, (prev, next) {
        // Only clear if route really changes and is not empty
        if (prev != null && next.isNotEmpty && prev != next) {
          widget.state.leaveAllGazeViews();
          widget.state.snap.reset();
          // The new page may still be sliding in, and its elements may have painted at a mid-transition offset: re-measure once the route change
          // frame is laid out (the settle of a running transition is re-measured by the state itself).
          WidgetsBinding.instance.addPostFrameCallback((_) => widget.state.refreshBounds());
          WidgetsBinding.instance.ensureVisualUpdate();
        }
      });
    // Any scroll anywhere in the app moves gaze elements without repainting
    // them (retained RepaintBoundary layers are only re-offset), which would
    // leave GazeBoundsReporter's cached bounds at the pre-scroll positions.
    // Invalidate the cache so the gaze sweep hit-tests against live bounds
    // until the elements repaint.
    return NotificationListener<ScrollNotification>(
      onNotification: (_) {
        widget.state.invalidateBounds();
        return false;
      },
      child: widget.child,
    );
  }
}
