//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../../theme/example_theme.dart';
import '../section_card.dart';
import '../slider_value_label.dart';
import 'keyboard_size_preview.dart';

/// The keyboard sizing controls: four independent, persisted size settings on [GazeInteractiveState] - the key font, the key icon,
/// the utility-button font and the utility-button icon - each with its own [GazeSlider].
///
/// Every setting defaults to "auto" (a stored value of [gazeInteractiveKeyboardSizeAuto]): the keyboard then sizes that content to
/// each box (see [GazeKeyboardKeySizing]). Picking a step switches just that setting to a fixed size; the reset arrow of its slider
/// goes back to auto for only that setting. A live preview at the bottom reflects all four current values.
class KeyboardSizeControls extends ConsumerWidget {
  const KeyboardSizeControls({super.key, required this.route});

  final String route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.read(gazeInteractiveProvider);
    void edit(GazeSettings Function(GazeSettings s) change) => ref.read(state.settings.notifier).edit(change);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ExampleTheme.spaceS,
      children: [
        Text(
          'Key sizes: each control defaults to Auto (sized per key). Pick a step to fix a size; the reset arrow on the Auto step brings Auto back.',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        // Each preview sits above the sliders it shows, so the keys stay in view while their sizes are changed.
        const KeyboardKeysPreview(),
        const SizedBox(height: 4),
        _KeyboardSizeSlider(
          route: route,
          title: 'Key font',
          description: 'Font size of the letters on the keyboard keys.',
          value: ref.watch(gazeKeyboardFontSizeProvider),
          values: const [0, 12, 16, 20, 24, 28, 32, 36, 40],
          onChanged: (value) => edit((s) => s.copyWith(keyboardFontSize: value)),
          onAuto: () => edit((s) => s.copyWith(keyboardFontSize: gazeInteractiveKeyboardSizeAuto)),
        ),
        _KeyboardSizeSlider(
          route: route,
          title: 'Key icon',
          description: 'Size of the icons on the keyboard keys.',
          value: ref.watch(gazeKeyboardIconSizeProvider),
          values: const [0, 15, 20, 25, 30, 35, 40, 45, 50],
          onChanged: (value) => edit((s) => s.copyWith(keyboardIconSize: value)),
          onAuto: () => edit((s) => s.copyWith(keyboardIconSize: gazeInteractiveKeyboardSizeAuto)),
        ),
        const SizedBox(height: 4),
        const KeyboardUtilityPreview(),
        const SizedBox(height: 4),
        _KeyboardSizeSlider(
          route: route,
          title: 'Utility font',
          description: 'Font size of the labels on the utility buttons.',
          value: ref.watch(gazeKeyboardUtilityFontSizeProvider),
          values: const [0, 10, 14, 18, 22, 26, 30],
          onChanged: (value) => edit((s) => s.copyWith(keyboardUtilityFontSize: value)),
          onAuto: () => edit((s) => s.copyWith(keyboardUtilityFontSize: gazeInteractiveKeyboardSizeAuto)),
        ),
        _KeyboardSizeSlider(
          route: route,
          title: 'Utility icon',
          description: 'Size of the icons on the utility buttons.',
          value: ref.watch(gazeKeyboardUtilityIconSizeProvider),
          values: const [0, 12, 18, 24, 30, 36, 45],
          onChanged: (value) => edit((s) => s.copyWith(keyboardUtilityIconSize: value)),
          onAuto: () => edit((s) => s.copyWith(keyboardUtilityIconSize: gazeInteractiveKeyboardSizeAuto)),
        ),
      ],
    );
  }
}

/// One labelled slider bound to a single persisted size setting. "Auto" is the first step (value 0): while the stored [value] is auto it is the
/// selected step, otherwise it shows the reset arrow and selecting it calls [onAuto]; any other step fixes a size.
class _KeyboardSizeSlider extends StatelessWidget {
  const _KeyboardSizeSlider({
    required this.route,
    required this.title,
    required this.description,
    required this.value,
    required this.values,
    required this.onChanged,
    required this.onAuto,
  });

  final String route;
  final String title;
  final String description;
  final double value;
  final List<int> values;
  final ValueChanged<double> onChanged;
  final VoidCallback onAuto;

  @override
  Widget build(BuildContext context) {
    final isAuto = value <= gazeInteractiveKeyboardSizeAuto;
    return SectionCard(
      title: title,
      description: description,
      child: GazeSlider(
        route: route,
        values: values,
        value: isAuto ? 0 : value.round(),
        onChanged: (v) => v == 0 ? onAuto() : onChanged(v.toDouble()),
        stepBuilder: (context, step) => step.value == 0 ? const Text('Auto', style: TextStyle(fontSize: 10)) : sliderValueLabel(context, step),
        defaultValue: 0,
      ),
    );
  }
}
