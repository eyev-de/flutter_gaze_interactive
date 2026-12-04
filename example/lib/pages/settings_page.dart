//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../navigation/example_page.dart';
import '../widgets/gaze_page.dart';
import '../widgets/section_card.dart';
import '../widgets/slider_value_label.dart';

/// Settings: the dwell time per element group.
///
/// The standard dwell of buttons, switches and the like and the keyboard dwell of the keyboard keys and utility buttons. Every element
/// can still override its group with its own `dwellMs` / `animationDuration`.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static final String _route = ExamplePage.settings.route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.read(gazeInteractiveProvider);
    return GazePage(
      route: _route,
      title: 'Settings',
      children: [
        Text('Dwell time', style: Theme.of(context).textTheme.titleLarge),
        Text(
          'How long the highlight box needs to land on an element. The keyboard keys have their own dwell time.',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        _DwellSlider(
          title: 'Buttons',
          description: 'Dwell time in ms of buttons, switches and the like.',
          value: ref.watch(state.duration),
          onChanged: (value) => ref.read(state.settings.notifier).edit((s) => s.copyWith(duration: value)),
        ),
        _DwellSlider(
          title: 'Keyboard',
          description: 'Dwell time in ms of the keyboard keys and utility buttons.',
          value: ref.watch(state.keyboardDuration),
          onChanged: (value) => ref.read(state.settings.notifier).edit((s) => s.copyWith(keyboardDuration: value)),
        ),
      ],
    );
  }
}

class _DwellSlider extends StatelessWidget {
  const _DwellSlider({required this.title, required this.description, required this.value, required this.onChanged});

  final String title;
  final String description;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      description: description,
      child: GazeSlider.range(
        route: SettingsPage._route,
        min: gazeInteractiveMinDuration,
        max: gazeInteractiveMaxDuration,
        step: 200,
        value: value,
        onChanged: onChanged,
        stepBuilder: sliderValueLabel,
      ),
    );
  }
}
