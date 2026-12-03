//  Gaze Widgets Lib
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:shared_preferences/shared_preferences.dart';

import 'constants.dart';
import 'local_store_notifier.dart';

class GazeInteractiveDurationLocalNotifier extends LocalStoreNotifier<int> {
  GazeInteractiveDurationLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveDuration', gazeInteractiveDefaultDuration, persist: persist);
}

// keyboard: dwell time of the keyboard keys and utility buttons (GazeDwellGroup.keyboard). Migration: when the key is absent, the value of
// the default dwell time (gazeInteractiveDuration) is taken over, so existing users keep their keyboard timing.
class GazeInteractiveKeyboardDurationLocalNotifier extends LocalStoreNotifier<int> {
  GazeInteractiveKeyboardDurationLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(
        sharedPreferences,
        'gazeInteractiveKeyboardDuration',
        gazeInteractiveDefaultDuration,
        initialValue: sharedPreferences.containsKey('gazeInteractiveKeyboardDuration') ? null : sharedPreferences.getInt('gazeInteractiveDuration'),
        persist: persist,
      );
}

class GazeInteractiveScrollFactorLocalNotifier extends LocalStoreNotifier<double> {
  GazeInteractiveScrollFactorLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveScrollFactor', gazeInteractiveDefaultScrollFactor, persist: persist);
}

// pointer: color (GazePointerType.passive)
class GazeInteractivePointerColorPassiveLocalNotifier extends LocalStoreNotifier<String> {
  GazeInteractivePointerColorPassiveLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveGazePointerColorPassive', gazeInteractiveDefaultPointerColorPassive, persist: persist);
}

// pointer: color (GazePointerType.active)
class GazeInteractivePointerColorActiveLocalNotifier extends LocalStoreNotifier<String> {
  GazeInteractivePointerColorActiveLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveGazePointerColorActive', gazeInteractiveDefaultPointerColorActive, persist: persist);
}

// pointer: opacity
class GazeInteractivePointerOpacityLocalNotifier extends LocalStoreNotifier<double> {
  GazeInteractivePointerOpacityLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveGazePointerOpacity', gazeInteractiveDefaultPointerOpacity, persist: persist);
}

// pointer: size
class GazeInteractivePointerSizeLocalNotifier extends LocalStoreNotifier<double> {
  GazeInteractivePointerSizeLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveGazePointerSize', gazeInteractiveDefaultPointerSize, persist: persist);
}

class GazeInteractiveFixationRadiusLocalNotifier extends LocalStoreNotifier<double> {
  GazeInteractiveFixationRadiusLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveFixationRadius', gazeInteractiveDefaultFixationRadius, persist: persist);
}

class GazeInteractiveRecoverTimeLocalNotifier extends LocalStoreNotifier<int> {
  GazeInteractiveRecoverTimeLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveRecoverTime', gazeInteractiveDefaultRecoverTime, persist: persist);
}

class GazeInteractiveClickSoundVolumeLocalNotifier extends LocalStoreNotifier<int> {
  GazeInteractiveClickSoundVolumeLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveClickSoundVolume', gazeInteractiveDefaultClickSoundVolume, persist: persist);
}

class GazeInteractiveClickSoundTypeLocalNotifier extends LocalStoreNotifier<String> {
  GazeInteractiveClickSoundTypeLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveClickSoundType', gazeInteractiveDefaultClickSoundType, persist: persist);
}

// factor to increase gaze duration on a button when re-selecting by staying on the button (if reselectable = true)
class GazeInteractiveReselectionAccelerationNotifier extends LocalStoreNotifier<double> {
  GazeInteractiveReselectionAccelerationNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveReselectionAcceleration', gazeInteractiveDefaultReselectionAcceleration, persist: persist);
}

// How often a letter key is reselected including a gazeInteractiveDefaultReselectionAcceleration - Factor
// per repeat by staying on this letter with the gaze pointer (if reselectable = true)
class GazeInteractiveReselectionNumberOfLetterKeysNotifier extends LocalStoreNotifier<int> {
  GazeInteractiveReselectionNumberOfLetterKeysNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveReselectionNumberOfLetterKeys', gazeInteractiveDefaultReselectionNumberOfLetterKeys, persist: persist);
}

// keyboard: font size of the characters displayed on the keys (0 == auto, see GazeKeyboardKeySizing)
class GazeInteractiveKeyboardFontSizeLocalNotifier extends LocalStoreNotifier<double> {
  GazeInteractiveKeyboardFontSizeLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveKeyboardFontSize', gazeInteractiveKeyboardSizeAuto, persist: persist);
}

// keyboard: size of the icons displayed on the keys (0 == auto, see GazeKeyboardKeySizing)
class GazeInteractiveKeyboardIconSizeLocalNotifier extends LocalStoreNotifier<double> {
  GazeInteractiveKeyboardIconSizeLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveKeyboardIconSize', gazeInteractiveKeyboardSizeAuto, persist: persist);
}

// keyboard: font size of the labels displayed on the utility buttons (0 == auto, see GazeKeyboardKeySizing)
class GazeInteractiveKeyboardUtilityFontSizeLocalNotifier extends LocalStoreNotifier<double> {
  GazeInteractiveKeyboardUtilityFontSizeLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveKeyboardUtilityFontSize', gazeInteractiveKeyboardSizeAuto, persist: persist);
}

// keyboard: size of the icons displayed on the utility buttons (0 == auto, see GazeKeyboardKeySizing)
class GazeInteractiveKeyboardUtilityIconSizeLocalNotifier extends LocalStoreNotifier<double> {
  GazeInteractiveKeyboardUtilityIconSizeLocalNotifier(SharedPreferences sharedPreferences, {bool persist = true})
    : super(sharedPreferences, 'gazeInteractiveKeyboardUtilityIconSize', gazeInteractiveKeyboardSizeAuto, persist: persist);
}
