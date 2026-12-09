//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import '../core/gaze_click_sound_type.enum.dart';
import '../core/gaze_click_sound_volume.enum.dart';

/// Plays the click sound that confirms a gaze selection. Hosts can replace the default `AudioplayersGazeSoundPlayer`.
// ignore: one_member_abstracts, an interface that hosts implement
abstract class GazeSoundPlayer {
  /// Plays one click of [type] at [volume]. The future completes when the click was started (or dropped); callers on the press path must not
  /// await it.
  Future<void> playClick({required GazeClickSoundType type, required GazeClickSoundVolume volume});
}
