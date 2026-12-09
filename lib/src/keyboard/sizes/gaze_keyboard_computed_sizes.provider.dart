//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'gaze_keyboard_computed_size.notifier.dart';
import 'gaze_keyboard_size_constants.dart';

typedef _ComputedSizeProvider = NotifierProvider<GazeKeyboardComputedSizeNotifier, double>;

_ComputedSizeProvider _computed(double initial) => NotifierProvider<GazeKeyboardComputedSizeNotifier, double>(() => GazeKeyboardComputedSizeNotifier(initial));

// Until the keyboard has laid out once, every computed size is the design baseline.

/// The key font size the keyboard actually uses.
final gazeKeyboardComputedFontSizeProvider = _computed(gazeInteractiveDefaultKeyboardFontSize);

/// The key icon size the keyboard actually uses.
final gazeKeyboardComputedIconSizeProvider = _computed(gazeInteractiveDefaultKeyboardIconSize);

/// The utility button font size the keyboard actually uses.
final gazeKeyboardComputedUtilityFontSizeProvider = _computed(gazeInteractiveDefaultKeyboardUtilityFontSize);

/// The utility button icon size the keyboard actually uses.
final gazeKeyboardComputedUtilityIconSizeProvider = _computed(gazeInteractiveDefaultKeyboardUtilityIconSize);
