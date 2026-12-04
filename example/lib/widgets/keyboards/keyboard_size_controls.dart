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
/// each box (see [GazeKeyboardKeySizing]). Picking a step switches just that setting to a fixed size; its own "Auto" button
/// resets only that setting. A live preview at the bottom reflects all four current values.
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
        Text('Keyboard sizing', style: Theme.of(context).textTheme.titleLarge),
        Text(
          'Each control defaults to Auto (sized per key). Pick a step to fix a size, or press its Auto to reset.',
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
          values: const [12, 16, 20, 24, 28, 32, 36, 40],
          autoPreviewValue: GazeKeyboardKeySizing.optimalFontSize(const BoxConstraints(maxWidth: 64, maxHeight: 64)),
          onChanged: (value) => edit((s) => s.copyWith(keyboardFontSize: value)),
          onAuto: () => edit((s) => s.copyWith(keyboardFontSize: gazeInteractiveKeyboardSizeAuto)),
        ),
        _KeyboardSizeSlider(
          route: route,
          title: 'Key icon',
          description: 'Size of the icons on the keyboard keys.',
          value: ref.watch(gazeKeyboardIconSizeProvider),
          values: const [15, 20, 25, 30, 35, 40, 45, 50],
          autoPreviewValue: GazeKeyboardKeySizing.optimalIconSize(const BoxConstraints(maxWidth: 64, maxHeight: 64)),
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
          values: const [10, 14, 18, 22, 26, 30],
          autoPreviewValue: GazeKeyboardKeySizing.optimalUtilityFontSize(const BoxConstraints(maxWidth: 90, maxHeight: 64)),
          onChanged: (value) => edit((s) => s.copyWith(keyboardUtilityFontSize: value)),
          onAuto: () => edit((s) => s.copyWith(keyboardUtilityFontSize: gazeInteractiveKeyboardSizeAuto)),
        ),
        _KeyboardSizeSlider(
          route: route,
          title: 'Utility icon',
          description: 'Size of the icons on the utility buttons.',
          value: ref.watch(gazeKeyboardUtilityIconSizeProvider),
          values: const [12, 18, 24, 30, 36, 45],
          autoPreviewValue: GazeKeyboardKeySizing.optimalUtilityIconSize(const BoxConstraints(maxWidth: 90, maxHeight: 64)),
          onChanged: (value) => edit((s) => s.copyWith(keyboardUtilityIconSize: value)),
          onAuto: () => edit((s) => s.copyWith(keyboardUtilityIconSize: gazeInteractiveKeyboardSizeAuto)),
        ),
      ],
    );
  }
}

/// One labelled slider bound to a single persisted size setting. When the stored [value] is "auto" the slider parks at the step nearest to
/// [autoPreviewValue] (a representative optimal) and the "Auto" button is disabled; picking a step fixes a size and re-enables it.
class _KeyboardSizeSlider extends StatelessWidget {
  const _KeyboardSizeSlider({
    required this.route,
    required this.title,
    required this.description,
    required this.value,
    required this.values,
    required this.autoPreviewValue,
    required this.onChanged,
    required this.onAuto,
  });

  final String route;
  final String title;
  final String description;
  final double value;
  final List<int> values;
  final double autoPreviewValue;
  final ValueChanged<double> onChanged;
  final VoidCallback onAuto;

  @override
  Widget build(BuildContext context) {
    final isAuto = value <= gazeInteractiveKeyboardSizeAuto;
    return SectionCard(
      title: title,
      description: description,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ExampleTheme.spaceM,
        children: [
          GazeSlider(
            route: route,
            values: values,
            value: (isAuto ? autoPreviewValue : value).round(),
            onChanged: (v) => onChanged(v.toDouble()),
            stepBuilder: sliderValueLabel,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 120,
              height: 48,
              child: GazeButton(
                color: ExampleTheme.background,
                onTap: isAuto ? null : onAuto,
                properties: GazeButtonProperties(
                  route: route,
                  innerPadding: EdgeInsets.zero,
                  borderRadius: BorderRadius.circular(24),
                  text: Text('Auto', style: ExampleTheme.buttonLabel()),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
