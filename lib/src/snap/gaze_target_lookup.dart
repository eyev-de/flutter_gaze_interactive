//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import '../core/gaze_element_data.dart';

/// Implemented by the `State` of the widget that registers a selectable (the `GazeTarget`): the snap runtime reads these two values live from the
/// `State` under the element's key, so the snap layer does not depend on the widgets.
abstract interface class GazeTargetLookupSource {
  /// Whether the snap runtime may activate the element at all.
  bool get gazeInteractive;

  /// Extra gaze hit area outside the element's box, per side.
  EdgeInsets get gazeHitInsets;
}

/// The [GazeTargetLookupSource] behind [element], read live (never cached at registration), or null for any other element or while its context is
/// not available.
GazeTargetLookupSource? gazeTargetSourceOf(GazeElementData element) {
  final state = element.key.currentState;
  return state is GazeTargetLookupSource ? (state as GazeTargetLookupSource?) : null;
}

/// Whether [element] is currently gaze interactive. Read live, so a button that toggles interactivity is never judged on a stale value. Defaults to
/// true for elements that are not a `GazeTarget`.
bool isGazeInteractive(GazeElementData element) => gazeTargetSourceOf(element)?.gazeInteractive ?? true;

/// The gaze hit rect of [element] with the given visual [bounds]: the bounds grown by the `gazeHitInsets` of its `GazeTarget`.
Rect gazeHitRect(GazeElementData element, Rect bounds) => gazeTargetSourceOf(element)?.gazeHitInsets.inflateRect(bounds) ?? bounds;
