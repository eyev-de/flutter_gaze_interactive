//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/core/constants.dart';

void main() {
  group('GazeSettings', () {
    test('defaults are the library defaults', () {
      const settings = GazeSettings();
      expect(settings.duration, gazeInteractiveDefaultDuration);
      expect(settings.keyboardDuration, gazeInteractiveDefaultDuration);
      expect(settings.recoverTime, gazeInteractiveDefaultRecoverTime);
      expect(settings.scrollFactor, gazeInteractiveDefaultScrollFactor);
      expect(settings.fixationRadius, gazeInteractiveDefaultFixationRadius);
      expect(settings.clickSoundVolume, gazeInteractiveDefaultClickSoundVolume);
      expect(settings.clickSoundType, gazeInteractiveDefaultClickSoundType);
      expect(settings.reselectionAcceleration, gazeInteractiveDefaultReselectionAcceleration);
      expect(settings.keyboardFontSize, gazeInteractiveKeyboardSizeAuto);
      expect(settings.keyboardIconSize, gazeInteractiveKeyboardSizeAuto);
      expect(settings.keyboardUtilityFontSize, gazeInteractiveKeyboardSizeAuto);
      expect(settings.keyboardUtilityIconSize, gazeInteractiveKeyboardSizeAuto);
      expect(settings.pointerStyle.colorArgb, 0xFFFFBF6E);
      expect(settings.pointerStyle.size, gazeInteractiveDefaultPointerSize);
      expect(settings.pointerStyle.opacity, gazeInteractiveDefaultPointerOpacity);
    });

    test('copyWith replaces only the given fields', () {
      const base = GazeSettings();
      final copy = base.copyWith(duration: 700, clickSoundType: 'Tick', pointerStyle: const GazePointerStyle(size: 30));
      expect(copy.duration, 700);
      expect(copy.clickSoundType, 'Tick');
      expect(copy.pointerStyle.size, 30);
      expect(copy.recoverTime, base.recoverTime);
      expect(copy.keyboardDuration, base.keyboardDuration);
      expect(base.copyWith(), base);
    });

    test('equality and hashCode follow every field', () {
      const a = GazeSettings(duration: 700);
      const b = GazeSettings(duration: 700);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == const GazeSettings(duration: 701), isFalse);
      expect(a == a.copyWith(keyboardUtilityIconSize: 30), isFalse);
      expect(a == a.copyWith(pointerStyle: const GazePointerStyle(centerDot: true)), isFalse);
    });
  });
}
