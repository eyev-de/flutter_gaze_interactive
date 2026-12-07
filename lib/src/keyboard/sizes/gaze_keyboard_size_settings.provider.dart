//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../gaze_interactive_provider.dart';
import '../../settings/gaze_settings.dart';

// The persisted, user-adjustable keyboard sizes live in GazeSettings (host visible, one store); the keyboard layer reads them here. 0 = auto.

Provider<double> _setting(double Function(GazeSettings settings) field) =>
    Provider<double>((ref) => ref.watch(ref.watch(gazeInteractiveProvider).settings.select(field)));

/// Font size of the characters on the keyboard keys; 0 = auto.
final gazeKeyboardFontSizeProvider = _setting((s) => s.keyboardFontSize);

/// Size of the icons on the keyboard keys; 0 = auto.
final gazeKeyboardIconSizeProvider = _setting((s) => s.keyboardIconSize);

/// Font size of the labels on the keyboard utility buttons; 0 = auto.
final gazeKeyboardUtilityFontSizeProvider = _setting((s) => s.keyboardUtilityFontSize);

/// Size of the icons on the keyboard utility buttons; 0 = auto.
final gazeKeyboardUtilityIconSizeProvider = _setting((s) => s.keyboardUtilityIconSize);
