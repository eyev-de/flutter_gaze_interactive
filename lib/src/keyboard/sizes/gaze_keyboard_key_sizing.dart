//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/constants.dart';
import 'gaze_keyboard_size_constants.dart';

/// Computes key content sizes from the box a key occupies.
///
/// Used while the persisted size setting (`GazeSettings.keyboardFontSize`, ...) is "auto" ([gazeInteractiveKeyboardSizeAuto], a value <= 0): the size
/// then adapts to the key dimensions, so the keyboard stays big on any screen. Hosts can call it to preview the auto sizes.
class GazeKeyboardKeySizing {
  const GazeKeyboardKeySizing._();

  /// Font size for the characters of a key of the given [constraints].
  static double optimalFontSize(BoxConstraints constraints) => _optimal(
    constraints,
    heightFactor: 0.42,
    widthFactor: 0.6,
    min: gazeInteractiveMinKeyboardFontSize,
    max: gazeInteractiveMaxKeyboardFontSize,
    fallback: gazeInteractiveDefaultKeyboardFontSize,
  );

  /// Font size for a stacked key (two characters on top of each other, e.g. `. ,`). Each line gets a smaller share of the key height than a single
  /// line, and the budget stays conservative to leave room for the gap between the lines.
  static double optimalStackedFontSize(BoxConstraints constraints) => _optimal(
    constraints,
    heightFactor: 0.26,
    widthFactor: 0.5,
    min: gazeInteractiveMinKeyboardFontSize,
    max: gazeInteractiveMaxKeyboardFontSize,
    fallback: gazeInteractiveDefaultKeyboardFontSize,
  );

  /// Icon size for a key of the given [constraints].
  static double optimalIconSize(BoxConstraints constraints) => _optimal(
    constraints,
    heightFactor: 0.52,
    widthFactor: 0.7,
    min: gazeInteractiveMinKeyboardIconSize,
    max: gazeInteractiveMaxKeyboardIconSize,
    fallback: gazeInteractiveDefaultKeyboardIconSize,
  );

  /// Icon size for a utility button of the given [constraints]; the icon sits over a label, so it gets a smaller share than a key icon.
  static double optimalUtilityIconSize(BoxConstraints constraints) => _optimal(
    constraints,
    heightFactor: 0.34,
    widthFactor: 0.5,
    min: gazeInteractiveMinKeyboardUtilityIconSize,
    max: gazeInteractiveMaxKeyboardUtilityIconSize,
    fallback: gazeInteractiveDefaultKeyboardUtilityIconSize,
  );

  /// Font size for the label of a utility button of the given [constraints]; smaller than the icon share (see [optimalUtilityIconSize]).
  static double optimalUtilityFontSize(BoxConstraints constraints) => _optimal(
    constraints,
    heightFactor: 0.22,
    widthFactor: 0.45,
    min: gazeInteractiveMinKeyboardUtilityFontSize,
    max: gazeInteractiveMaxKeyboardUtilityFontSize,
    fallback: gazeInteractiveDefaultKeyboardUtilityFontSize,
  );

  /// The larger size that still fits both dimensions, clamped into [min]..[max]; [fallback] when both dimensions are unbounded.
  static double _optimal(
    BoxConstraints constraints, {
    required double heightFactor,
    required double widthFactor,
    required double min,
    required double max,
    required double fallback,
  }) {
    final candidates = <double>[
      if (constraints.maxHeight.isFinite) constraints.maxHeight * heightFactor,
      if (constraints.maxWidth.isFinite) constraints.maxWidth * widthFactor,
    ];
    if (candidates.isEmpty) return fallback;
    return candidates.reduce(math.min).clamp(min, max).toDouble();
  }
}
