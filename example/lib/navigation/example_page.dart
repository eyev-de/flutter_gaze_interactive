//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

/// Route strings of the example. Every page has its own route; the gaze only reaches elements of the current route.
abstract final class ExampleRoutes {
  /// Navigation rail: reachable on every page (see `ExampleShell`), but not while a dialog is open.
  static const nav = '/nav';

  /// The on-screen keyboard dialog.
  static const keyboard = '/dialog';

  /// The date picker dialog.
  static const datePicker = '/date-picker';
}

/// The pages of the example, one per category.
enum ExamplePage {
  pointerSnap('/pointer-snap', 'Pointer & Snap', Icons.ads_click),
  buttons('/buttons', 'Buttons', Icons.smart_button),
  keyboards('/keyboards', 'Keyboards', Icons.keyboard),
  settings('/settings', 'Settings', Icons.tune);

  const ExamplePage(this.route, this.label, this.icon);

  final String route;
  final String label;
  final IconData icon;

  /// Whether [route] is the route of one of the pages (as opposed to a dialog route).
  static bool isPageRoute(String route) => values.any((page) => page.route == route);
}

/// The page that is shown. Changing it must go through [ExamplePageNotifier.show] so the gaze route follows.
final examplePageProvider = NotifierProvider<ExamplePageNotifier, ExamplePage>(ExamplePageNotifier.new);

class ExamplePageNotifier extends Notifier<ExamplePage> {
  @override
  ExamplePage build() => ExamplePage.pointerSnap;

  /// Shows [page] and moves the gaze to its route.
  void show(ExamplePage page) {
    state = page;
    ref.read(gazeInteractiveProvider).currentRoute = page.route;
  }
}
