//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../theme/example_theme.dart';
import '../tracker/gaze_source.dart';
import '../tracker/tracker_indicator.dart';
import 'example_page.dart';

/// Gaze-operable navigation: one [GazeButton] per page, the tracker indicator at the bottom.
class ExampleNavRail extends ConsumerWidget {
  const ExampleNavRail({super.key, this.tracker});

  final GazeSource? tracker;

  /// A quarter of the screen width, between [minWidth] and [maxWidth]: the iPad is used in landscape with the tracker below, so the
  /// buttons are big gaze targets and labels like "Pointer & Snap" fit.
  static const double minWidth = 260;
  static const double maxWidth = 320;
  static const double widthFraction = 0.25;

  static double widthFor(double screenWidth) => (screenWidth * widthFraction).clamp(minWidth, maxWidth);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(examplePageProvider);
    return Container(
      width: widthFor(MediaQuery.sizeOf(context).width),
      color: ExampleTheme.surface.withValues(alpha: 0.5),
      child: SafeArea(
        right: false,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(ExampleTheme.spaceM),
                child: Column(
                  spacing: ExampleTheme.spaceM,
                  children: [
                    for (final page in ExamplePage.values)
                      Expanded(
                        child: GazeButton(
                          color: page == current ? ExampleTheme.accent : ExampleTheme.surface,
                          onTap: () => ref.read(examplePageProvider.notifier).show(page),
                          properties: GazeButtonProperties(
                            route: ExampleRoutes.nav,
                            gazeInteractive: page != current,
                            borderRadius: ExampleTheme.borderRadius,
                            innerPadding: const EdgeInsets.all(ExampleTheme.spaceM),
                            icon: Icon(page.icon, color: page == current ? ExampleTheme.onAccent : ExampleTheme.text, size: 44),
                            text: Text(
                              page.label,
                              textAlign: TextAlign.center,
                              style: ExampleTheme.buttonLabel(selected: page == current).copyWith(fontSize: 22),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (tracker != null) TrackerIndicator(connected: tracker!.connected),
          ],
        ),
      ),
    );
  }
}
