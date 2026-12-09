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

const _durationKey = 'gazeInteractiveDuration';
const _keyboardDurationKey = 'gazeInteractiveKeyboardDuration';

/// Mounts a minimal tree that binds the state's ref.
Future<GazeInteractiveState> _mount(WidgetTester tester, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(await SharedPreferences.getInstance()));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [gazeInteractiveProvider.overrideWithValue(state)],
      child: Consumer(
        builder: (context, ref, _) {
          state.bindRef(() => ref);
          return const SizedBox();
        },
      ),
    ),
  );
  return state;
}

GazeElementData _element({int? dwellMs, GazeDwellGroup group = GazeDwellGroup.standard}) =>
    GazeElementData(key: GlobalKey(), dwellMs: dwellMs, dwellGroup: group);

/// The resolved dwell of [group] with the settings the state currently holds.
int _dwellForGroup(GazeInteractiveState state, GazeDwellGroup group, {int? overrideMs}) =>
    state.ref.read(state.settings).dwellMsFor(group, overrideMs: overrideMs);

/// The resolved dwell of [element]: its own override, else its group's setting.
int _dwellFor(GazeInteractiveState state, GazeElementData element) => _dwellForGroup(state, element.dwellGroup, overrideMs: element.dwellMs);

void main() {
  group('dwell resolution chain', () {
    testWidgets('standard group uses duration, keyboard group uses keyboardDuration', (tester) async {
      final state = await _mount(tester, {_durationKey: 700, _keyboardDurationKey: 400});
      expect(_dwellForGroup(state, GazeDwellGroup.standard), 700);
      expect(_dwellForGroup(state, GazeDwellGroup.keyboard), 400);
      expect(_dwellFor(state, _element()), 700);
      expect(_dwellFor(state, _element(group: GazeDwellGroup.keyboard)), 400);
    });

    testWidgets('element override wins over keyboard and default', (tester) async {
      final state = await _mount(tester, {_durationKey: 700, _keyboardDurationKey: 400});
      expect(_dwellFor(state, _element(dwellMs: 250)), 250);
      expect(_dwellFor(state, _element(dwellMs: 250, group: GazeDwellGroup.keyboard)), 250);
      expect(_dwellForGroup(state, GazeDwellGroup.keyboard, overrideMs: 123), 123);
    });

    testWidgets('changing a setting changes the resolved dwell and the derived provider', (tester) async {
      final state = await _mount(tester, {_durationKey: 700, _keyboardDurationKey: 400});
      await tester.runAsync(() => state.ref.read(state.settings.notifier).edit((s) => s.copyWith(keyboardDuration: 900)));
      expect(_dwellForGroup(state, GazeDwellGroup.keyboard), 900);
      expect(_dwellForGroup(state, GazeDwellGroup.standard), 700);
      expect(state.ref.read(state.keyboardDuration), 900);
    });

    test('GazeElementData defaults: no override, standard group', () {
      final element = GazeElementData(key: GlobalKey());
      expect(element.dwellMs, isNull);
      expect(element.dwellGroup, GazeDwellGroup.standard);
    });
  });
}
