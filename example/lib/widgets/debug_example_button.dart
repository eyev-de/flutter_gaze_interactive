//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../state/debug_providers.dart';
import '../theme/example_theme.dart';

/// A refresh button in a randomly sized box; every tap gives it a new random corner shape.
class DebugExampleButton extends ConsumerWidget {
  DebugExampleButton({super.key, required this.route});

  final String route;
  final _rnd = Random();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final borderRadius = ref.watch(debugButtonRadiusProvider);
    // random width with min 100 and max 400
    final width = Random().nextInt(300) + 100;
    // random height with min 100 and max 200
    final height = Random().nextInt(100) + 100;
    return SizedBox(
      width: 400,
      height: 200,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: width.toDouble(),
          height: height.toDouble(),
          child: GazeButton(
            color: ExampleTheme.accent,
            properties: GazeButtonProperties(
              route: route,
              borderRadius: borderRadius,
              // Fires again while the gaze stays on it (after the repeat pause), so it keeps changing its shape under a resting gaze.
              reselectable: true,
              icon: const Icon(Icons.refresh, color: ExampleTheme.onAccent),
            ),
            onTap: () {
              final borderRadius = randomBorderRadius(maxRadius: 200);
              ref.read(debugButtonRadiusProvider.notifier).set(borderRadius);
            },
          ),
        ),
      ),
    );
  }

  BorderRadius randomBorderRadius({double maxRadius = 120.0}) {
    double r() => _rnd.nextDouble() * maxRadius;
    switch (_rnd.nextInt(6)) {
      case 0:
        return BorderRadius.zero;
      case 1:
        final radius = r();
        return BorderRadius.all(Radius.circular(radius));
      case 2:
        return BorderRadius.horizontal(left: Radius.circular(r()), right: Radius.circular(r()));
      case 3:
        return BorderRadius.vertical(top: Radius.circular(r()), bottom: Radius.circular(r()));
      case 4:
        return BorderRadius.only(
          topLeft: _rnd.nextBool() ? Radius.circular(r()) : Radius.zero,
          topRight: _rnd.nextBool() ? Radius.circular(r()) : Radius.zero,
          bottomLeft: _rnd.nextBool() ? Radius.circular(r()) : Radius.zero,
          bottomRight: _rnd.nextBool() ? Radius.circular(r()) : Radius.zero,
        );
      default:
        return BorderRadius.only(
          topLeft: Radius.circular(r()),
          topRight: Radius.circular(r()),
          bottomLeft: Radius.circular(r()),
          bottomRight: Radius.circular(r()),
        );
    }
  }
}
