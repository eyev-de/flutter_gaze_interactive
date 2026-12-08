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

  static const double _size = 56;

  @override
  Widget build(BuildContext context) {
    // A wrap instead of a row: in a narrow card the swatches flow into a second line (a single line, spread out, wherever they fit).
    return Wrap(alignment: WrapAlignment.spaceBetween, runSpacing: 8, children: [for (final argb in colors) _swatch(argb)]);
  }

  Widget _swatch(int argb) {
    final isSelected = argb == selected;
    final color = Color(argb);
    // Outer ring in the accent color with a gap to the swatch, so the selection reads on every color.
    return Container(
      width: _size + 12,
      height: _size + 12,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isSelected ? ExampleTheme.accent : Colors.transparent, width: 3),
      ),
      child: GazeButton(
        onTap: isSelected ? null : () => onChanged(argb),
        properties: GazeButtonProperties(
          route: route,
          gazeInteractive: !isSelected,
          borderRadius: BorderRadius.circular(_size / 2),
          innerPadding: EdgeInsets.zero,
        ),
        // Sized explicitly: GazeButton hands its child loose constraints, and an empty DecoratedBox would collapse to nothing.
        child: SizedBox.square(
          dimension: _size,
          child: DecoratedBox(
            // A thin outline keeps dark swatches (disabled colors) visible on the dark card.
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: ExampleTheme.textMuted.withValues(alpha: 0.5), width: 1.5),
            ),
            child: isSelected ? Center(child: Icon(Icons.check, color: ExampleTheme.onColor(color), size: 28)) : null,
          ),
        ),
      ),
    );
  }
}
