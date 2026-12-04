//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the animation settle refresh survives a bound ref whose widget is gone', (tester) async {
    final state = GazeInteractiveState(sharedPreferences: await _prefs());
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            state.bindRef(() => ref);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpWidget(const SizedBox());
    final controller = AnimationController(vsync: tester, duration: const Duration(milliseconds: 100))..forward();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    controller.dispose();
    expect(tester.takeException(), isNull);
  });
}

Future<SharedPreferences> _prefs() {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}
