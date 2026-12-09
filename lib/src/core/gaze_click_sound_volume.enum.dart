//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';

/// The click sound volume steps.
enum GazeClickSoundVolume {
  /// Muted.
  val0(0),

  /// Volume step 3.
  val3(3),

  /// Volume step 5 (the default).
  val5(5),

  /// Volume step 7.
  val7(7),

  /// Volume step 10 (loudest).
  val10(10);

  /// Creates a volume step with its persisted [value].
  const GazeClickSoundVolume(this.value);

  /// The persisted volume step (0, 3, 5, 7 or 10).
  final int value;

  /// The default volume step.
  static GazeClickSoundVolume getDefault() => val5;

  /// Resolves a volume step from its [value]; throws for unsupported numbers.
  static GazeClickSoundVolume getByNumber(int num) {
    return switch (num) {
      0 => val0,
      3 => val3,
      5 => val5,
      7 => val7,
      10 => val10,
      _ => throw Exception('$num is not a sound level we support, just (0,3,5,7,10)'),
    };
  }

  /// Speaker icon of this step; [active] selects the filled variant.
  IconData icon({bool active = false}) {
    return switch (this) {
      GazeClickSoundVolume.val0 => active ? CupertinoIcons.speaker_slash_fill : CupertinoIcons.speaker_slash,
      GazeClickSoundVolume.val3 => active ? CupertinoIcons.speaker_fill : CupertinoIcons.speaker,
      GazeClickSoundVolume.val5 => active ? CupertinoIcons.speaker_1_fill : CupertinoIcons.speaker_1,
      GazeClickSoundVolume.val7 => active ? CupertinoIcons.speaker_2_fill : CupertinoIcons.speaker_2,
      GazeClickSoundVolume.val10 => active ? CupertinoIcons.speaker_3_fill : CupertinoIcons.speaker_3,
    };
  }
}
