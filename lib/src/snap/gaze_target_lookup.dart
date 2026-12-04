//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import '../core/element_data.dart';
import '../widgets/target/gaze_target.dart';

/// The properties of the `GazeTarget` widget behind [element], read live (never cached at registration), or null for any other element or while
/// its context is not available.
GazeTargetProperties? gazeTargetPropertiesOf(GazeElementData element) {
  final widget = element.key.currentContext?.widget;
  return widget is GazeTarget ? widget.properties : null;
}

/// Whether [element] is currently gaze interactive. Read live, so a button that toggles interactivity is never judged on a stale value. Defaults to
/// true for elements that are not a `GazeTarget`.
bool isGazeInteractive(GazeElementData element) => gazeTargetPropertiesOf(element)?.gazeInteractive ?? true;

/// The gaze hit rect of [element] with the given visual [bounds]: the bounds grown by the `gazeHitInsets` of its `GazeTarget`.
Rect gazeHitRect(GazeElementData element, Rect bounds) => gazeTargetPropertiesOf(element)?.gazeHitInsets.inflateRect(bounds) ?? bounds;
