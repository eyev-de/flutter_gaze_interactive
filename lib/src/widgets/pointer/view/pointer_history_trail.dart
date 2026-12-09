//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions.dart';
import '../gaze_pointer_type.enum.dart';
import 'pointer_circle.dart';
import 'pointer_view.provider.dart';

/// The fading trail of the recent pointer positions of the history pointer.
class PointerHistoryTrail extends ConsumerWidget {
  /// Creates a trail whose circles have the diameter [size].
  const PointerHistoryTrail({super.key, required this.size});

  /// Diameter of each trail circle in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(pointerHistoryProvider);
    return Stack(
      children: [
        ...history.toList().mapIndexed((element, index) {
          return Positioned(
            left: element.$2.dx,
            top: element.$2.dy,
            child: TweenAnimationBuilder<double>(
              key: element.$1,
              tween: Tween(begin: 1, end: 0),
              duration: const Duration(seconds: 1),
              builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
              onEnd: () {
                if (history.isEmpty) return;
                if (index != history.length - 1) return;
                // Ensure that the last item is removed after fading out
                Future.delayed(const Duration(seconds: 1), history.removeLast);
              },
              child: PointerCircle(type: GazePointerType.history, size: size),
            ),
          );
        }),
      ],
    );
  }
}
