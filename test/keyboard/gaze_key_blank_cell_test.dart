//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';

void main() {
  testWidgets('a blank key cell keeps its width, so the keys after it stay in place', (tester) async {
    final state = GazeKeyboardState(controller: TextEditingController(), route: 'test', selectedKeyboardPlatformType: GazeKeyboardPlatformType.desktop);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: GazeInMemorySettingsStore()))],
        child: MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 300,
                height: 100,
                child: Row(
                  children: [
                    GazeKey(content: const GazeKeyText('a'), keyboardState: state),
                    // No character in this layer: a blank cell.
                    GazeKey(content: GazeKeyVariants.chars('', '', '', ''), keyboardState: state),
                    GazeKey(content: const GazeKeyText('b'), keyboardState: state),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Three cells of equal flex in 300 px: the third key starts at 200, not right after the first.
    expect(tester.getTopLeft(find.byType(GazeKey).at(2)).dx, closeTo(200, 0.5));
    expect(tester.getSize(find.byType(GazeKey).at(1)).width, closeTo(100, 0.5));
  });
}
