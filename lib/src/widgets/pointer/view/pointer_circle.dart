//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../gaze_interactive_provider.dart';
import '../gaze_pointer_type.enum.dart';
import 'pointer_view.provider.dart';

/// The filled circle of a pointer; a passive pointer can be replaced by `GazeInteractiveState.passivePointerBuilder`.
class PointerCircle extends ConsumerWidget {
  /// Creates a circle of [size] for the pointer of [type].
  const PointerCircle({super.key, required this.type, required this.size});

  /// Which pointer is drawn; selects the color.
  final GazePointerType type;

  /// Diameter of the circle in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = ref.watch(pointerColorProvider(type: type));
    final custom = type == GazePointerType.passive ? ref.read(gazeInteractiveProvider).passivePointerBuilder?.call(context, ref, size, color) : null;
    if (custom != null) return custom;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
