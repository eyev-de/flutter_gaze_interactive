//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

/// The content of a mobile key for the shift and signs state: [list] holds letter, shifted letter, sign and shifted sign.
dynamic gazeKeyVariant({required List<dynamic> list, required bool signs, required bool shift}) {
  if (list.length == 4) return shift ? (signs ? list[3] : list[1]) : (signs ? list[2] : list[0]);
  throw Exception('iOSKey not found, signs or shift key value might be null or key list length != 4');
}

/// The tile color of a mobile key for the shift and signs state (4 colors: like [gazeKeyVariant], 2 colors: normal and shifted), else null.
Color? gazeKeyVariantColor({required List<Color?> colors, required bool signs, required bool shift}) {
  if (colors.length == 4) return shift ? (signs ? colors[3] : colors[1]) : (signs ? colors[2] : colors[0]);
  if (colors.length == 2) return shift ? colors[1] : colors[0];
  return null;
}
