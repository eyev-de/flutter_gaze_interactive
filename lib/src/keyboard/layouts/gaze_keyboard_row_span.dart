//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

import '../keys/gaze_key.dart';

/// Several key rows next to one tall key that spans all of them at the right edge (the Enter key of the English mobile editor layout).
///
/// A layout puts it alone into a layout row. The keys grid gives that row [rowCount] row heights, so every spanned row is exactly as high as a
/// normal row and the [trailing] key covers all of them, gaps included.
class GazeKeyboardRowSpan extends StatelessWidget {
  /// Creates the [rows] with the tall [trailing] key on their right.
  const GazeKeyboardRowSpan({super.key, required this.rows, required this.trailing});

  /// The spanned rows, top to bottom; their keys fill the width left of [trailing].
  final List<List<Widget>> rows;

  /// The tall key right of the [rows]; its `widthRatio` is its width in flex units.
  final GazeKey trailing;

  /// Number of row heights the span occupies.
  int get rowCount => rows.length;

  /// Flex units of one row of the span, the [trailing] key included.
  int get columns => unitsOf(rows.first) + trailing.widthRatio.round();

  /// Number of row heights the layout [row] occupies: a [GazeKeyboardRowSpan] alone in its row spans several, every other row one.
  static int rowCountOf(List<Widget> row) => row.length == 1 && row.first is GazeKeyboardRowSpan ? (row.first as GazeKeyboardRowSpan).rowCount : 1;

  /// Flex units of the layout [row]: a [GazeKey] contributes its rounded `widthRatio`, a [GazeKeyboardRowSpan] its [columns], anything else (a spacer) 1.
  static int unitsOf(List<Widget> row) {
    var units = 0;
    for (final element in row) {
      units += switch (element) {
        GazeKey() => element.widthRatio.round(),
        GazeKeyboardRowSpan() => element.columns,
        _ => 1,
      };
    }
    return units;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: unitsOf(rows.first),
          child: Column(
            children: [for (final row in rows) Flexible(child: Row(children: row))],
          ),
        ),
        trailing,
      ],
    );
  }
}
