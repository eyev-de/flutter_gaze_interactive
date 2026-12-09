//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:gaze_interactive/api.dart';

import '../theme/example_theme.dart';

/// A row of round color swatches as gaze buttons. The [selected] one shows a check mark and an outer ring and is not selectable again.
class ColorSwatches extends StatelessWidget {
  const ColorSwatches({super.key, required this.route, required this.colors, required this.selected, required this.onChanged});

  final String route;

  /// The offered colors as ARGB values.
  final List<int> colors;

  /// The ARGB value of the current color, `null` when none of [colors] is chosen.
  final int? selected;

  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    // A wrap instead of a row: in a narrow card the swatches flow into a second line (a single line, spread out, wherever they fit).
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: 8,
      children: [for (final argb in colors) ColorSwatchButton(route: route, argb: argb, isSelected: argb == selected, onTap: () => onChanged(argb))],
    );
  }
}

/// One round color swatch as a gaze button; when [isSelected] it shows a check mark and an outer ring and is not selectable again.
///
/// The swatch is [swatchSize] wide; the ring and its gap add [ringExtent] to the total size.
class ColorSwatchButton extends StatelessWidget {
  const ColorSwatchButton({super.key, required this.route, required this.argb, required this.isSelected, required this.onTap, this.swatchSize = defaultSize});

  final String route;

  /// The ARGB value of the color.
  final int argb;

  final bool isSelected;

  /// Called when the swatch is selected; never while [isSelected].
  final VoidCallback onTap;

  /// Diameter of the colored circle.
  final double swatchSize;

  /// The default [swatchSize].
  static const double defaultSize = 56;

  /// Gap between the selection ring and the colored circle.
  static const double _ringGap = 4;

  /// Width of the selection ring.
  static const double _ringWidth = 3;

  /// Distance from the outer edge of the button to the visible colored circle (ring gap plus ring width).
  static const double circleInset = _ringGap + _ringWidth;

  /// What the ring and its gap add to the [swatchSize] on both sides (the total size is `swatchSize + ringExtent`).
  static const double ringExtent = 2 * circleInset;

  @override
  Widget build(BuildContext context) {
    final color = Color(argb);
    // Outer ring in the accent color with a gap to the swatch, so the selection reads on every color.
    return Container(
      width: swatchSize + ringExtent,
      height: swatchSize + ringExtent,
      padding: const EdgeInsets.all(_ringGap),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isSelected ? ExampleTheme.accent : Colors.transparent, width: _ringWidth),
      ),
      child: GazeButton(
        onTap: isSelected ? null : onTap,
        properties: GazeButtonProperties(
          route: route,
          gazeInteractive: !isSelected,
          borderRadius: BorderRadius.circular(swatchSize / 2),
          innerPadding: EdgeInsets.zero,
        ),
        // Sized explicitly: GazeButton hands its child loose constraints, and an empty DecoratedBox would collapse to nothing.
        child: SizedBox.square(
          dimension: swatchSize,
          child: DecoratedBox(
            // A thin outline keeps dark swatches (disabled colors) visible on the dark card.
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: ExampleTheme.textMuted.withValues(alpha: 0.5), width: 1.5),
            ),
            child: isSelected
                ? Center(
                    child: Icon(Icons.check, color: ExampleTheme.onColor(color), size: swatchSize / 2),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
