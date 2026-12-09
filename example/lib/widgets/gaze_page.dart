//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gaze_interactive/api.dart';

import '../theme/example_theme.dart';

/// Scaffold of an example page: a title and the [children] in a centered column that scrolls by gaze ([GazeScrollable]).
class GazePage extends StatefulWidget {
  const GazePage({super.key, required this.route, required this.title, required this.children});

  /// Gaze route of the page (also used by the scroll indicators).
  final String route;
  final String title;
  final List<Widget> children;

  @override
  State<GazePage> createState() => _GazePageState();
}

class _GazePageState extends State<GazePage> {
  static const GazeScrollableIndicatorSize _indicatorSize = GazeScrollableIndicatorSize.medium;

  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The scroll indicators lie on the top and bottom edge of the scrollable. A strip of their height above and below the scroll view
    // keeps them off the content: the content scrolls between the strips. On Android the SafeArea keeps them clear of the system bars
    // (immersive mode, they can show); elsewhere (iPad) they sit at the very screen edges.
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final indicator = _indicatorSize.size.height + _indicatorSize.padding.vertical;
    // The app theme colors the keyboard in the chosen key color; the page itself (slider, scroll indicators) stays in the example look.
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(extensions: [ExampleTheme.gazeTheme]),
      child: SafeArea(
        left: false,
        top: android,
        right: android,
        bottom: android,
        child: GazeScrollable(
          route: widget.route,
          controller: _controller,
          indicatorSize: _indicatorSize,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: indicator),
            child: SingleChildScrollView(
              controller: _controller,
              padding: const EdgeInsets.symmetric(vertical: ExampleTheme.spaceM, horizontal: ExampleTheme.spaceL),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ExampleTheme.spaceM,
                    children: [
                      Text(widget.title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                      ...widget.children,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
