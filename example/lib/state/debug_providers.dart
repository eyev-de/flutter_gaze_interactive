//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../theme/example_theme.dart';

final debugButtonRadiusProvider = NotifierProvider<GazeSimpleNotifier<BorderRadius>, BorderRadius>(() => GazeSimpleNotifier(BorderRadius.zero));

final debugGazePointerTypeProvider = NotifierProvider<GazeSimpleNotifier<GazePointerType>, GazePointerType>(() => GazeSimpleNotifier(GazePointerType.passive));

/// The accent of the keyboard keys (special keys, submit button; normal keys use a faded form of it). Example state only, not persisted.
final keyboardAccentProvider = NotifierProvider<GazeSimpleNotifier<Color>, Color>(() => GazeSimpleNotifier(ExampleTheme.keyboardAccent));

/// Index of the chosen delete color in [ExampleTheme.destructiveOptions]; an index, so the choice survives an accent change. Not persisted.
///
/// Read the color through [keyboardDestructiveColorProvider], which clamps the index.
final keyboardDestructiveIndexProvider = NotifierProvider<GazeSimpleNotifier<int>, int>(() => GazeSimpleNotifier(0));

/// Index of the chosen disabled color in [ExampleTheme.disabledOptions]; an index, so the choice survives an accent change. Not persisted.
///
/// Read the color through [keyboardDisabledColorProvider], which clamps the index.
final keyboardDisabledIndexProvider = NotifierProvider<GazeSimpleNotifier<int>, int>(() => GazeSimpleNotifier(0));

/// The delete color options for the current accent.
final keyboardDestructiveColorsProvider = Provider<List<Color>>((ref) => ExampleTheme.destructiveOptions(ref.watch(keyboardAccentProvider)));

/// The disabled color options for the current accent.
final keyboardDisabledColorsProvider = Provider<List<Color>>((ref) => ExampleTheme.disabledOptions(ref.watch(keyboardAccentProvider)));

/// The chosen delete color: the option at the chosen index (clamped into the list). Used by the theme and the settings swatches.
final keyboardDestructiveColorProvider = Provider<Color>(
  (ref) => _chosen(ref.watch(keyboardDestructiveColorsProvider), ref.watch(keyboardDestructiveIndexProvider)),
);

/// The chosen disabled color: the option at the chosen index (clamped into the list). Used by the theme and the settings swatches.
final keyboardDisabledColorProvider = Provider<Color>((ref) => _chosen(ref.watch(keyboardDisabledColorsProvider), ref.watch(keyboardDisabledIndexProvider)));

Color _chosen(List<Color> options, int index) => options[index.clamp(0, options.length - 1)];

/// The one keyboard theme: the chosen accent, delete and disabled colors on top of the example [GazeTheme]. Used by the app theme and the previews.
final keyboardGazeThemeProvider = Provider<GazeTheme>((ref) {
  return ExampleTheme.keyboardGazeTheme(
    ref.watch(keyboardAccentProvider),
    destructive: ref.watch(keyboardDestructiveColorProvider),
    disabled: ref.watch(keyboardDisabledColorProvider),
  );
});
