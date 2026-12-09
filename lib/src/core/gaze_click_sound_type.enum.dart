//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';

/// The available click sounds (each exists for the volume steps 3, 5, 7 and 10).
enum GazeClickSoundType {
  /// Typewriter click.
  typeWriter('Typewriter'),

  /// Laptop keyboard click.
  laptopKeyboard('Laptop Keyboard');

  /// Creates a sound type with its persisted [name].
  const GazeClickSoundType(this.name);

  /// The persisted, human readable name (see [getByName]).
  final String name;

  /// Resolves a sound type from its [name]; throws for unknown names.
  static GazeClickSoundType getByName(String name) {
    return switch (name) {
      'Typewriter' => GazeClickSoundType.typeWriter,
      'Laptop Keyboard' => GazeClickSoundType.laptopKeyboard,
      _ => throw Exception('$name is not a sound type we support, just ${GazeClickSoundType.values.map((v) => v.name).join(',')}'),
    };
  }

  /// Asset path of the sound file.
  String get source {
    return switch (this) {
      GazeClickSoundType.typeWriter => 'packages/gaze_interactive/lib/assets/click.mp3',
      GazeClickSoundType.laptopKeyboard => 'packages/gaze_interactive/lib/assets/space_click.m4a',
    };
  }

  /// Icon representing this sound type.
  IconData icon() {
    return switch (this) {
      GazeClickSoundType.typeWriter => MdiIcons.typewriter,
      GazeClickSoundType.laptopKeyboard => MdiIcons.keyboard,
    };
  }
}
