//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

/// The tile color of a key for the shift and signs state (4 colors: normal, shifted, signs, signs shifted; 2 colors: normal and shifted), else null.
Color? gazeKeyVariantColor({required List<Color?> colors, required bool signs, required bool shift}) {
  if (colors.length == 4) return shift ? (signs ? colors[3] : colors[1]) : (signs ? colors[2] : colors[0]);
  if (colors.length == 2) return shift ? colors[1] : colors[0];
  return null;
}
