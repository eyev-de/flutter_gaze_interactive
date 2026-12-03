import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _durationKey = 'gazeInteractiveDuration';
const _keyboardDurationKey = 'gazeInteractiveKeyboardDuration';

/// Mounts a minimal tree that binds the state's ref and returns the state's provider container for direct provider access.
Future<GazeInteractiveState> _mount(WidgetTester tester, Map<String, Object> prefs, {bool persistSettings = true}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final state = GazeInteractiveState(sharedPreferences: await SharedPreferences.getInstance(), persistSettings: persistSettings);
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
  // Resolve the settings once (their build() may schedule a write) and flush the zero-duration futures.
  state.dwellForGroup(GazeDwellGroup.standard);
  state.dwellForGroup(GazeDwellGroup.keyboard);
  await tester.pump(const Duration(milliseconds: 1));
  return state;
}

GazeElementData _element({int? dwellMs, GazeDwellGroup group = GazeDwellGroup.standard}) =>
    GazeElementData(key: GlobalKey(), dwellMs: dwellMs, dwellGroup: group);

void main() {
  group('dwell resolution chain', () {
    testWidgets('standard group uses duration, keyboard group uses keyboardDuration', (tester) async {
      final state = await _mount(tester, {_durationKey: 700, _keyboardDurationKey: 400});
      expect(state.dwellForGroup(GazeDwellGroup.standard), 700);
      expect(state.dwellForGroup(GazeDwellGroup.keyboard), 400);
      expect(state.dwellFor(_element()), 700);
      expect(state.dwellFor(_element(group: GazeDwellGroup.keyboard)), 400);
    });

    testWidgets('element override wins over keyboard and default', (tester) async {
      final state = await _mount(tester, {_durationKey: 700, _keyboardDurationKey: 400});
      expect(state.dwellFor(_element(dwellMs: 250)), 250);
      expect(state.dwellFor(_element(dwellMs: 250, group: GazeDwellGroup.keyboard)), 250);
      expect(state.dwellForGroup(GazeDwellGroup.keyboard, overrideMs: 123), 123);
    });

    testWidgets('changing a setting changes the resolved dwell', (tester) async {
      final state = await _mount(tester, {_durationKey: 700, _keyboardDurationKey: 400});
      await tester.runAsync(() => state.ref.read(state.keyboardDuration.notifier).update(900));
      expect(state.dwellForGroup(GazeDwellGroup.keyboard), 900);
      expect(state.dwellForGroup(GazeDwellGroup.standard), 700);
    });

    test('GazeElementData defaults: no override, standard group', () {
      final element = GazeElementData(key: GlobalKey());
      expect(element.dwellMs, isNull);
      expect(element.dwellGroup, GazeDwellGroup.standard);
    });
  });

  group('keyboard dwell migration', () {
    testWidgets('key absent: takes over the stored duration and stores it once', (tester) async {
      final state = await _mount(tester, {_durationKey: 650});
      expect(state.dwellForGroup(GazeDwellGroup.keyboard), 650);
      expect(state.sharedPreferences.getInt(_keyboardDurationKey), 650);
    });

    testWidgets('both absent: default duration', (tester) async {
      final state = await _mount(tester, {});
      expect(state.dwellForGroup(GazeDwellGroup.keyboard), gazeInteractiveDefaultDuration);
      expect(state.dwellForGroup(GazeDwellGroup.standard), gazeInteractiveDefaultDuration);
      expect(state.sharedPreferences.getInt(_keyboardDurationKey), gazeInteractiveDefaultDuration);
    });

    testWidgets('key present: stored keyboard value wins over the stored duration', (tester) async {
      final state = await _mount(tester, {_durationKey: 650, _keyboardDurationKey: 300});
      expect(state.dwellForGroup(GazeDwellGroup.keyboard), 300);
    });
  });

  group('persistSettings', () {
    testWidgets('false: build does not write, update only changes the state', (tester) async {
      final state = await _mount(tester, {_durationKey: 650}, persistSettings: false);
      final prefs = state.sharedPreferences;
      // Defaults and migrated values are NOT stored.
      expect(prefs.containsKey(_keyboardDurationKey), isFalse);
      expect(prefs.containsKey('gazeInteractiveRecoverTime'), isFalse);
      expect(state.dwellForGroup(GazeDwellGroup.keyboard), 650);

      await tester.runAsync(() => state.ref.read(state.keyboardDuration.notifier).update(111));
      await tester.runAsync(() => state.ref.read(state.duration.notifier).update(222));
      expect(state.dwellForGroup(GazeDwellGroup.keyboard), 111);
      expect(state.dwellForGroup(GazeDwellGroup.standard), 222);
      expect(prefs.containsKey(_keyboardDurationKey), isFalse);
      expect(prefs.getInt(_durationKey), 650);
    });

    testWidgets('true: update persists', (tester) async {
      final state = await _mount(tester, {_durationKey: 650});
      await tester.runAsync(() => state.ref.read(state.keyboardDuration.notifier).update(111));
      expect(state.sharedPreferences.getInt(_keyboardDurationKey), 111);
    });

    testWidgets('build does not rewrite an existing value', (tester) async {
      final state = await _mount(tester, {_durationKey: 650, _keyboardDurationKey: 300});
      // Another engine changes the stored value behind this engine's back; a late build write-back must not clobber it.
      await state.sharedPreferences.setInt(_durationKey, 999);
      state.dwellForGroup(GazeDwellGroup.standard);
      await tester.pump(const Duration(milliseconds: 1));
      expect(state.sharedPreferences.getInt(_durationKey), 999);
    });
  });
}
