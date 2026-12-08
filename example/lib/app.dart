//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import 'navigation/example_nav_rail.dart';
import 'navigation/example_shell.dart';
import 'state/debug_providers.dart';
import 'theme/example_theme.dart';
import 'tracker/gaze_source.dart';

/// The example app: a dark Material app around the [ExampleShell].
class MyApp extends ConsumerWidget {
  const MyApp({super.key, this.tracker});

  /// Optional Skyle tracker whose connection state is shown in the navigation.
  final GazeSource? tracker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      home: ExampleShell(tracker: tracker),
      title: 'Gaze Keyboard Demo',
      theme: ExampleTheme.data(keyboardTheme: ref.watch(keyboardGazeThemeProvider)),
      // The pointer sits above the Navigator (app level), so it stays on top of every route: dialogs (date picker) and pushed keyboards included.
      builder: (context, child) => Stack(children: [child ?? const SizedBox.shrink(), const _AppPointer()]),
    );
  }
}

/// The app-level gaze pointer in the pointer type chosen on the Pointer & Snap page.
class _AppPointer extends ConsumerWidget {
  const _AppPointer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = ref.watch(debugGazePointerTypeProvider);
    // Without an eye tracker the pointer starts in the free strip right of the navigation (mouse / touch drag), away from the content.
    final railWidth = ExampleNavRail.widthFor(MediaQuery.sizeOf(context).width);
    return GazePointerView(
      state: GazePointerState(type: type),
      initialPosition: Offset(railWidth + 70, 270),
    );
  }
}
