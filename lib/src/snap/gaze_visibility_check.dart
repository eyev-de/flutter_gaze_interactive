//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import '../core/gaze_element_data.dart';

/// Why [element] is not really on screen, or null when it is.
///
/// Its subtree must be mounted, not paused (`TickerMode` - the switch an `Overlay` / `Navigator` turns off for a route below an opaque route) and
/// every ancestor must actually paint it (`RenderObject.paintsChild`: false for an `Offstage` subtree and the hidden children of an `IndexedStack`).
/// Registered elements keep their last cached bounds while their page is offstage, so the bounds alone say nothing about whether the gaze can
/// operate them.
///
/// Deliberately no hit test: pointer widgets drawn on top of the gaze point (game sprites, the invisible pointer views of overlay windows) and
/// IgnorePointer / click-through hosts would hide perfectly visible buttons from it.
String? gazeUnreachableReason(GazeElementData element) {
  final context = element.key.currentContext;
  if (context == null || !context.mounted) return 'unmounted';
  if (!TickerMode.getValuesNotifier(context).value.enabled) return 'tickerMode off';
  // The hidden children of an IndexedStack (and Visibility subtrees): their render parent still claims to paint them.
  if (!Visibility.of(context)) return 'Visibility hidden';
  RenderObject? child = context.findRenderObject();
  if (child == null || !child.attached) return 'no render object';
  var parent = child.parent;
  while (parent != null) {
    if (!parent.paintsChild(child!)) return 'not painted by ${parent.runtimeType}';
    child = parent;
    parent = parent.parent;
  }
  return null;
}
