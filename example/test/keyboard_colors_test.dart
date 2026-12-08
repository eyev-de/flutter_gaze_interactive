//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:example/app.dart';
import 'package:example/state/debug_providers.dart';
import 'package:example/theme/example_theme.dart';
import 'package:example/widgets/color_swatches.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';

double _hueDistance(Color a, Color b) {
  final d = (HSLColor.fromColor(a).hue - HSLColor.fromColor(b).hue).abs() % 360;
  return d > 180 ? 360 - d : d;
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

void main() {
  group('keyboard color derivation', () {
    test('the options are distinct and the first one is the default', () {
      for (final accent in ExampleTheme.keyboardAccents) {
        final destructive = ExampleTheme.destructiveOptions(accent);
        final disabled = ExampleTheme.disabledOptions(accent);
        expect(destructive.length, 3);
        expect(disabled.length, 3);
        expect(destructive.map((c) => c.toARGB32()).toSet().length, destructive.length);
        expect(disabled.map((c) => c.toARGB32()).toSet().length, disabled.length);

        final theme = ExampleTheme.keyboardGazeTheme(accent);
        expect(theme.destructive, destructive.first);
        expect(theme.disabledButton, disabled.first);
        expect(theme.disabledContent, ExampleTheme.disabledContentOn(disabled.first));

        final chosen = ExampleTheme.keyboardGazeTheme(accent, destructive: destructive[2], disabled: disabled[2]);
        expect(chosen.destructive, destructive[2]);
        expect(chosen.disabledButton, disabled[2]);
      }
    });

    test('there are six accents and none is red or pink', () {
      expect(ExampleTheme.keyboardAccents.length, 6);
      expect(ExampleTheme.keyboardAccents.first, ExampleTheme.keyboardAccent);
      for (final accent in ExampleTheme.keyboardAccents) {
        final hue = HSLColor.fromColor(accent).hue;
        expect(hue > 20 && hue < 330, isTrue, reason: 'accent $accent has the red / pink hue $hue');
        expect(_hueDistance(accent, ExampleTheme.accent), greaterThanOrEqualTo(25), reason: 'accent $accent is too close to the UI teal');
      }
      // Distinct from each other.
      for (final a in ExampleTheme.keyboardAccents) {
        for (final b in ExampleTheme.keyboardAccents) {
          if (a != b) expect(_hueDistance(a, b), greaterThanOrEqualTo(25), reason: '$a and $b are too close');
        }
      }
    });

    test('delete options are reds that differ clearly in hue from the accent and keep readable content', () {
      for (final accent in ExampleTheme.keyboardAccents) {
        for (final color in ExampleTheme.destructiveOptions(accent)) {
          final reason = 'accent $accent, delete $color';
          expect(_hueDistance(color, accent), greaterThanOrEqualTo(30), reason: reason);
          final hue = HSLColor.fromColor(color).hue;
          expect(hue <= 20 || hue >= 335, isTrue, reason: '$reason must stay in the red family, hue $hue');
          expect(color, Color(color.toARGB32()), reason: '$reason must be quantized to 8-bit ARGB');
          final best = _contrast(color, ExampleTheme.text) > _contrast(color, const Color(0xFF111111))
              ? _contrast(color, ExampleTheme.text)
              : _contrast(color, const Color(0xFF111111));
          expect(best, greaterThanOrEqualTo(4.5), reason: reason);
        }
      }
    });

    test('the delete options depend on the accent', () {
      final sets = [for (final accent in ExampleTheme.keyboardAccents) ExampleTheme.destructiveOptions(accent).map((c) => c.toARGB32()).toList()];
      for (var i = 0; i < sets.length; i++) {
        for (var j = i + 1; j < sets.length; j++) {
          expect(sets[i], isNot(sets[j]), reason: 'accents $i and $j have the same delete options');
        }
      }
    });

    test('disabled options are darker and less saturated than the faded accent', () {
      for (final accent in ExampleTheme.keyboardAccents) {
        final faded = Color.alphaBlend(accent.withValues(alpha: 0.4), ExampleTheme.background);
        for (final color in ExampleTheme.disabledOptions(accent)) {
          expect(color.computeLuminance(), lessThan(faded.computeLuminance()), reason: 'accent $accent, disabled $color');
          expect(HSVColor.fromColor(color).saturation, lessThan(HSVColor.fromColor(faded).saturation), reason: 'accent $accent, disabled $color');
        }
      }
    });

    test('the disabled content stays readable but muted on every disabled option', () {
      for (final accent in ExampleTheme.keyboardAccents) {
        for (final color in ExampleTheme.disabledOptions(accent)) {
          final ratio = _contrast(ExampleTheme.disabledContentOn(color), color);
          expect(ratio, inInclusiveRange(2.5, 7), reason: 'accent $accent, disabled $color');
        }
      }
    });
  });

  group('settings page', () {
    testWidgets('every delete and disabled swatch can be selected without an invalid index', (tester) async {
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final state = GazeInteractiveState(settingsStore: InMemoryGazeSettingsStore());
      await tester.pumpWidget(GazeContext(state: state, child: const MyApp()));
      await tester.pump();
      await tester.tap(find.text('Settings'));
      await tester.pump();

      final buttons = find.byType(ColorSwatchButton);
      // 6 accents, 3 delete and 3 disabled swatches.
      expect(buttons, findsNWidgets(12));
      final container = ProviderScope.containerOf(tester.element(buttons.first));

      // The swatches are shown lightest first, so find each option by its color, not by its display position; tap each, selected or not.
      for (final (indexProvider, colorProvider, optionsProvider) in [
        (keyboardDestructiveIndexProvider, keyboardDestructiveColorProvider, keyboardDestructiveColorsProvider),
        (keyboardDisabledIndexProvider, keyboardDisabledColorProvider, keyboardDisabledColorsProvider),
      ]) {
        final options = container.read(optionsProvider);
        for (var i = options.length - 1; i >= 0; i--) {
          final swatch = find.byWidgetPredicate((w) => w is ColorSwatchButton && w.argb == options[i].toARGB32());
          expect(swatch, findsOneWidget, reason: 'option $i');
          final onTap = tester.widget<GazeButton>(find.descendant(of: swatch, matching: find.byType(GazeButton))).onTap;
          if (onTap != null) {
            onTap();
            await tester.pump();
          }
          expect(tester.takeException(), isNull, reason: 'option $i');
          expect(container.read(indexProvider), i, reason: 'option $i');
          expect(container.read(colorProvider), options[i], reason: 'option $i');
          expect(container.read(keyboardGazeThemeProvider), isNotNull);
        }
      }
    });

    test('the chosen color is clamped for any stored index', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final options = container.read(keyboardDestructiveColorsProvider);
      container.read(keyboardDestructiveIndexProvider.notifier).set(-1);
      expect(container.read(keyboardDestructiveColorProvider), options.first);
      container.read(keyboardDestructiveIndexProvider.notifier).set(99);
      expect(container.read(keyboardDestructiveColorProvider), options.last);
      container.read(keyboardDisabledIndexProvider.notifier).set(-1);
      expect(container.read(keyboardDisabledColorProvider), container.read(keyboardDisabledColorsProvider).first);
    });
  });
}
