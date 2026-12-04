//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';

void main() {
  group('InMemoryGazeSettingsStore', () {
    test('starts with the default settings', () {
      expect(InMemoryGazeSettingsStore().load(), const GazeSettings());
    });

    test('starts with the given settings', () {
      expect(InMemoryGazeSettingsStore(const GazeSettings(duration: 700)).load().duration, 700);
    });

    test('load returns what save stored and save is counted', () async {
      final store = InMemoryGazeSettingsStore();
      await store.save(const GazeSettings(recoverTime: 2000));
      expect(store.load().recoverTime, 2000);
      expect(store.saveCount, 1);
    });
  });

  group('GazeSettingsController', () {
    test('update changes the value, notifies and saves', () async {
      final store = InMemoryGazeSettingsStore();
      final controller = GazeSettingsController(store);
      var notified = 0;
      controller.addListener(() => notified++);
      await controller.edit((s) => s.copyWith(duration: 900));
      expect(controller.value.duration, 900);
      expect(notified, 1);
      expect(store.load().duration, 900);
    });

    test('persist false changes only memory', () async {
      final store = InMemoryGazeSettingsStore();
      final controller = GazeSettingsController(store);
      await controller.edit((s) => s.copyWith(duration: 900), persist: false);
      expect(controller.value.duration, 900);
      expect(store.saveCount, 0);
    });

    test('an in-memory pointer style is not saved by another persisted change', () async {
      final store = InMemoryGazeSettingsStore();
      final controller = GazeSettingsController(store);
      const runtimeStyle = GazePointerStyle(colorArgb: 0xFF00BCD4, size: 30);
      await controller.edit((s) => s.copyWith(pointerStyle: runtimeStyle), persist: false);
      await controller.edit((s) => s.copyWith(recoverTime: 2000));
      expect(store.load().recoverTime, 2000);
      expect(store.load().pointerStyle, GazeSettings.defaultPointerStyle);
      expect(controller.value.pointerStyle, runtimeStyle);
    });

    test('a persisted pointer style change is saved', () async {
      final store = InMemoryGazeSettingsStore();
      final controller = GazeSettingsController(store);
      const style = GazePointerStyle(colorArgb: 0xFF00BCD4, size: 30);
      await controller.edit((s) => s.copyWith(pointerStyle: style));
      expect(store.load().pointerStyle, style);
    });
  });
}
