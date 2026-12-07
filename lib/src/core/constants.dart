//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

const gazeInteractiveDefaultDuration = 1800;
const gazeInteractiveMinDuration = 400; // Not validated
const gazeInteractiveMaxDuration = 2000; // Not validated

const gazeInteractiveDefaultScrollFactor = 80.0;
const gazeInteractiveMinScrollFactor = 40.0; // Not validated
const gazeInteractiveMaxScrollFactor = 120.0; // Not validated

const gazeInteractiveDefaultRecoverTime = 3000;
const gazeInteractiveMinRecoverTime = 1500; // Not validated
const gazeInteractiveMaxRecoverTime = 3000; // Not validated

const gazeInteractiveDefaultClickSoundVolume = 5;
const gazeInteractiveDefaultClickSoundType = 'Typewriter';

/// Gaze Pointer Settings
const gazeInteractiveDefaultPointerColorPassive = 'FFBF6E'; // Colors.yellow

const gazeInteractiveDefaultPointerOpacity = 0.6;

const gazeInteractiveDefaultPointerSize = 55.0;
const gazeInteractiveMinPointerSize = 10.0; // Not validated
const gazeInteractiveMaxPointerSize = 70.0; // Not validated

const gazeInteractiveDefaultFixationRadius = 100.0;

const gazeInteractiveDefaultReselectionAcceleration = 0.75;

/// A persisted keyboard size (`GazeSettings.keyboardFontSize`, ...) of 0 means "auto": the keyboard computes the size from the box of each key.
const gazeInteractiveKeyboardSizeAuto = 0.0;

// Drop the held snap target (and with it the running dwell) if no gaze update arrives within this
// window - prevents unintended dwell clicks when tracking is lost.
const gazeInteractiveCursorIdleTimeoutMs = 100;
