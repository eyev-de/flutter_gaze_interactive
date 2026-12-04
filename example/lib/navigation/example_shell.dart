//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../pages/buttons_page.dart';
import '../pages/keyboards_page.dart';
import '../pages/pointer_snap_page.dart';
import '../pages/settings_page.dart';
import '../tracker/skyle_gaze_source.dart';
import 'example_nav_rail.dart';
import 'example_page.dart';

/// The frame of the example: navigation rail on the left, the current page next to it, the gaze pointer on top.
class ExampleShell extends ConsumerStatefulWidget {
  const ExampleShell({super.key, this.tracker});

  final SkyleGazeSource? tracker;

  @override
  ConsumerState<ExampleShell> createState() => _ExampleShellState();
}

class _ExampleShellState extends ConsumerState<ExampleShell> {
  late final GazeInteractiveState _gaze = ref.read(gazeInteractiveProvider);

  @override
  void initState() {
    super.initState();
    _gaze
      ..routeFilter = _routeFilter
      ..currentRoute = ref.read(examplePageProvider).route;
  }

  @override
  void dispose() {
    _gaze.routeFilter = null;
    super.dispose();
  }

  /// An element is reachable on its own route; the navigation rail on every page route (but not while a dialog is open).
  static bool _routeMatches(String? itemRoute, String currentRoute) {
    if (itemRoute == null || itemRoute == currentRoute) return true;
    return itemRoute == ExampleRoutes.nav && ExamplePage.isPageRoute(currentRoute);
  }

  bool _routeFilter(String? itemRoute, String currentRoute) => _routeMatches(itemRoute, currentRoute);

  @override
  Widget build(BuildContext context) {
    final page = ref.watch(examplePageProvider);
    return Scaffold(
      body: Stack(
        children: [
          Row(
            children: [
              ExampleNavRail(tracker: widget.tracker),
              Expanded(
                child: switch (page) {
                  ExamplePage.buttons => const ButtonsPage(),
                  ExamplePage.keyboards => const KeyboardsPage(),
                  ExamplePage.pointerSnap => const PointerSnapPage(),
                  ExamplePage.settings => const SettingsPage(),
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
