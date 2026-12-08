//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../core/gaze_dwell_group.enum.dart';
import '../core/gaze_pointer_style.dart';

/// Immutable snapshot of every user setting of gaze_interactive.
///
/// Persistence is not part of it, see `GazeSettingsStore`. The defaults are the `gazeInteractiveDefault...` constants.
@immutable
class GazeSettings {
  /// Creates settings; every omitted field has its default.
  const GazeSettings({
    this.duration = gazeInteractiveDefaultDuration,
    this.keyboardDuration = gazeInteractiveDefaultDuration,
    this.recoverTime = gazeInteractiveDefaultRecoverTime,
    this.scrollFactor = gazeInteractiveDefaultScrollFactor,
    this.fixationRadius = gazeInteractiveDefaultFixationRadius,
    this.clickSoundVolume = gazeInteractiveDefaultClickSoundVolume,
    this.clickSoundType = gazeInteractiveDefaultClickSoundType,
    this.reselectionAcceleration = gazeInteractiveDefaultReselectionAcceleration,
    this.keyboardFontSize = gazeInteractiveKeyboardSizeAuto,
    this.keyboardIconSize = gazeInteractiveKeyboardSizeAuto,
    this.keyboardUtilityFontSize = gazeInteractiveKeyboardSizeAuto,
    this.keyboardUtilityIconSize = gazeInteractiveKeyboardSizeAuto,
    this.pointerStyle = defaultPointerStyle,
  });

  /// The pointer style of a fresh install: the former default pointer settings (amber, 55 px, 0.6 opacity).
  static const GazePointerStyle defaultPointerStyle = GazePointerStyle(colorArgb: 0xFFFFBF6E, size: gazeInteractiveDefaultPointerSize);

  /// Default dwell time in ms (`GazeDwellGroup.standard`).
  final int duration;

  /// Dwell time in ms of the keyboard keys and utility buttons (`GazeDwellGroup.keyboard`).
  final int keyboardDuration;

  /// Time in ms before a selectable fires again while it stays under the gaze.
  final int recoverTime;

  /// Maximum scroll speed of gaze scrolling.
  final double scrollFactor;

  /// Radius in logical px around a fixation point inside which the gaze counts as still.
  final double fixationRadius;

  /// Click sound volume step (`GazeClickSoundVolume.value`).
  final int clickSoundVolume;

  /// Click sound name (`GazeClickSoundType.name`).
  final String clickSoundType;

  /// Factor applied to the dwell of a reselectable element that is selected again.
  final double reselectionAcceleration;

  /// Font size of the keyboard keys; 0 = auto.
  final double keyboardFontSize;

  /// Icon size of the keyboard keys; 0 = auto.
  final double keyboardIconSize;

  /// Font size of the keyboard utility buttons; 0 = auto.
  final double keyboardUtilityFontSize;

  /// Icon size of the keyboard utility buttons; 0 = auto.
  final double keyboardUtilityIconSize;

  /// Look of the gaze pointer ring and the snap highlight box.
  final GazePointerStyle pointerStyle;

  /// Resolved dwell time in ms of an element of [group]: [overrideMs] if set, else the setting of the group.
  int dwellMsFor(GazeDwellGroup group, {int? overrideMs}) => overrideMs ?? (group == GazeDwellGroup.keyboard ? keyboardDuration : duration);

  /// A copy with the given fields replaced.
  GazeSettings copyWith({
    int? duration,
    int? keyboardDuration,
    int? recoverTime,
    double? scrollFactor,
    double? fixationRadius,
    int? clickSoundVolume,
    String? clickSoundType,
    double? reselectionAcceleration,
    double? keyboardFontSize,
    double? keyboardIconSize,
    double? keyboardUtilityFontSize,
    double? keyboardUtilityIconSize,
    GazePointerStyle? pointerStyle,
  }) {
    return GazeSettings(
      duration: duration ?? this.duration,
      keyboardDuration: keyboardDuration ?? this.keyboardDuration,
      recoverTime: recoverTime ?? this.recoverTime,
      scrollFactor: scrollFactor ?? this.scrollFactor,
      fixationRadius: fixationRadius ?? this.fixationRadius,
      clickSoundVolume: clickSoundVolume ?? this.clickSoundVolume,
      clickSoundType: clickSoundType ?? this.clickSoundType,
      reselectionAcceleration: reselectionAcceleration ?? this.reselectionAcceleration,
      keyboardFontSize: keyboardFontSize ?? this.keyboardFontSize,
      keyboardIconSize: keyboardIconSize ?? this.keyboardIconSize,
      keyboardUtilityFontSize: keyboardUtilityFontSize ?? this.keyboardUtilityFontSize,
      keyboardUtilityIconSize: keyboardUtilityIconSize ?? this.keyboardUtilityIconSize,
      pointerStyle: pointerStyle ?? this.pointerStyle,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GazeSettings &&
      other.duration == duration &&
      other.keyboardDuration == keyboardDuration &&
      other.recoverTime == recoverTime &&
      other.scrollFactor == scrollFactor &&
      other.fixationRadius == fixationRadius &&
      other.clickSoundVolume == clickSoundVolume &&
      other.clickSoundType == clickSoundType &&
      other.reselectionAcceleration == reselectionAcceleration &&
      other.keyboardFontSize == keyboardFontSize &&
      other.keyboardIconSize == keyboardIconSize &&
      other.keyboardUtilityFontSize == keyboardUtilityFontSize &&
      other.keyboardUtilityIconSize == keyboardUtilityIconSize &&
      other.pointerStyle == pointerStyle;

  @override
  int get hashCode => Object.hash(
    duration,
    keyboardDuration,
    recoverTime,
    scrollFactor,
    fixationRadius,
    clickSoundVolume,
    clickSoundType,
    reselectionAcceleration,
    keyboardFontSize,
    keyboardIconSize,
    keyboardUtilityFontSize,
    keyboardUtilityIconSize,
    pointerStyle,
  );
}
