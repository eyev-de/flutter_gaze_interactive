//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import 'button/button.dart';

class GazeRadioButton extends StatelessWidget {
  GazeRadioButton({
    super.key,
    required this.route,
    required this.selected,
    required this.onTap,
    this.size = 30,
    this.color = Colors.yellow,
    this.innerPadding = const EdgeInsets.all(60),
    this.dwellMs,
  });

  final String route;
  final bool selected;
  final void Function() onTap;
  final double size;
  final Color color;
  final EdgeInsets innerPadding;

  /// Dwell time override in ms; `null` = the default dwell time applies.
  final int? dwellMs;

  @override
  Widget build(BuildContext context) {
    // The gaze target is round like the radio itself: the snap box follows the button's border radius, so a fixed rounded-rect radius drew a
    // rectangular box around a round control. Half the outer extent makes the hit area a circle (a stadium if the padding is uneven).
    final outer = size + innerPadding.horizontal > size + innerPadding.vertical ? size + innerPadding.horizontal : size + innerPadding.vertical;
    return GazeButton(
      onTap: selected ? null : onTap,
      properties: GazeButtonProperties(
        route: route,
        animationDuration: dwellMs,
        direction: Axis.horizontal,
        gazeInteractive: !selected,
        borderRadius: BorderRadius.circular(outer / 2),
      ),
      child: Padding(
        padding: innerPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IgnorePointer(
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? color : null,
                  border: selected ? null : Border.all(color: color, width: 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
