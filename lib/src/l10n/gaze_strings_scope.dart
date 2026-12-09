//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import 'gaze_strings.dart';

/// Provides [strings] to the gaze widgets below it. Place it below the app's `Localizations` (for example in `MaterialApp.builder`) to pass
/// translated texts.
class GazeStringsScope extends InheritedWidget {
  /// Creates a scope for [strings].
  const GazeStringsScope({super.key, required this.strings, required super.child});

  /// The texts of the gaze widgets below.
  final GazeStrings strings;

  /// The strings of the nearest scope, or null when there is none.
  static GazeStrings? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<GazeStringsScope>()?.strings;

  @override
  bool updateShouldNotify(GazeStringsScope oldWidget) => strings != oldWidget.strings;
}
