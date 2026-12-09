//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import 'button/gaze_button.dart';

/// A round radio button that is activated by gaze. A selected button is drawn filled and cannot be activated.
class GazeRadioButton extends StatelessWidget {
  /// Creates a radio button on [route]; [onTap] is called when the unselected button is activated.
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

  /// The route the button belongs to.
  final String route;

  /// Whether this option is selected.
  final bool selected;

  /// Called when the unselected button is tapped or gazed at.
  final void Function() onTap;

  /// Diameter of the radio circle in logical pixels.
  final double size;

  /// Color of the circle outline, or of its fill when [selected].
  final Color color;

  /// Padding around the circle; it also enlarges the gaze hit area.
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
