//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

/// Default dwell time in ms.
const gazeInteractiveDefaultDuration = 1800;

/// Lower bound of the dwell time in ms (not validated by the library).
const gazeInteractiveMinDuration = 400;

/// Upper bound of the dwell time in ms (not validated by the library).
const gazeInteractiveMaxDuration = 2000;

/// Default maximum scroll speed of gaze scrolling (logical px per scroll tick).
const gazeInteractiveDefaultScrollFactor = 80.0;

/// Lower bound of the scroll factor (not validated by the library).
const gazeInteractiveMinScrollFactor = 40.0;

/// Upper bound of the scroll factor (not validated by the library).
const gazeInteractiveMaxScrollFactor = 120.0;

/// Default time in ms before a selectable fires again while it stays under the gaze.
const gazeInteractiveDefaultRecoverTime = 3000;

/// Lower bound of the recover time in ms (not validated by the library).
const gazeInteractiveMinRecoverTime = 1500;

/// Upper bound of the recover time in ms (not validated by the library).
const gazeInteractiveMaxRecoverTime = 3000;

/// Default click sound volume step (0, 3, 5, 7 or 10, see `GazeClickSoundVolume`).
const gazeInteractiveDefaultClickSoundVolume = 5;

/// Default click sound, by `GazeClickSoundType.name`.
const gazeInteractiveDefaultClickSoundType = 'Typewriter';

/// Default color of the passive gaze pointer as an RGB hex string (without alpha).
const gazeInteractiveDefaultPointerColorPassive = 'FFBF6E';

/// Default opacity of the gaze pointer (0..1).
const gazeInteractiveDefaultPointerOpacity = 0.6;

/// Default diameter of the gaze pointer in logical px.
const gazeInteractiveDefaultPointerSize = 55.0;

/// Lower bound of the pointer size in logical px (not validated by the library).
const gazeInteractiveMinPointerSize = 10.0;

/// Upper bound of the pointer size in logical px (not validated by the library).
const gazeInteractiveMaxPointerSize = 70.0;

/// Default radius in logical px around a fixation point inside which the gaze counts as still.
const gazeInteractiveDefaultFixationRadius = 100.0;

/// Default factor applied to the dwell of a reselectable element that is selected again (below 1 = faster).
const gazeInteractiveDefaultReselectionAcceleration = 0.75;

/// A persisted keyboard size (`GazeSettings.keyboardFontSize`, ...) of 0 means "auto": the keyboard computes the size from the box of each key.
const gazeInteractiveKeyboardSizeAuto = 0.0;

/// Drop the held snap target (and with it the running dwell) if no gaze update arrives within this window in ms - prevents unintended dwell clicks when
/// tracking is lost.
const gazeInteractiveCursorIdleTimeoutMs = 100;
