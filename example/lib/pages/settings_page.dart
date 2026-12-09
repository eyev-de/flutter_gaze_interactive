//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../navigation/example_page.dart';
import '../state/debug_providers.dart';
import '../theme/example_theme.dart';
import '../widgets/color_swatches.dart';
import '../widgets/gaze_page.dart';
import '../widgets/keyboards/keyboard_size_controls.dart';
import '../widgets/keyboards/keyboard_size_preview.dart';
import '../widgets/section_card.dart';
import '../widgets/slider_value_label.dart';

/// Settings: dwell times per element group, repeat pause, the keyboard (key color and sizes), gaze scroll speed and the click sound.
///
/// Every slider offers a few clearly distinct steps instead of the full range, so each step is a big target and a change is noticeable.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static final String _route = ExamplePage.settings.route;

  /// Dwell times in ms; 1800 is the package default.
  static const List<int> _dwellTimes = [600, 900, 1200, 1500, 1800];

  /// Repeat pauses in ms, within the package range (1500 - 3000).
  static const List<int> _recoverTimes = [1500, 2000, 2500, 3000];

  /// Gaze scroll speeds, within the package range (40 - 120).
  static const List<int> _scrollFactors = [40, 60, 80, 100, 120];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.read(gazeInteractiveProvider);
    void edit(GazeSettings Function(GazeSettings s) change) => ref.read(state.settings.notifier).edit(change);
    final soundType = ref.watch(state.clickSoundType);
    // A sound setting is only understood when heard: play the click with the new setting right after the change.
    void editAndPreviewSound(GazeSettings Function(GazeSettings s) change) {
      edit(change);
      Future.microtask(() => state.playClickSound().catchError((Object _) {}));
    }

    return GazePage(
      route: _route,
      title: 'Settings',
      children: [
        Text('General', style: Theme.of(context).textTheme.titleLarge),
        _SliderCard(
          title: 'Buttons',
          description: 'How long (ms) the box needs to close in on a button, switch or slider step before it is selected.',
          values: _dwellTimes,
          value: ref.watch(state.duration),
          onChanged: (v) => edit((s) => s.copyWith(duration: v)),
          defaultValue: gazeInteractiveDefaultDuration,
        ),
        _SliderCard(
          title: 'Repeat pause',
          description: 'How long (ms) the gaze has to stay on a button after a click before the same button can be selected again.',
          values: _recoverTimes,
          value: ref.watch(state.recoverTime),
          onChanged: (v) => edit((s) => s.copyWith(recoverTime: v)),
          defaultValue: gazeInteractiveDefaultRecoverTime,
        ),
        _SliderCard(
          title: 'Scroll speed',
          description: 'Maximum speed of gaze scrolling when you look at the top or bottom edge of a scroll area.',
          values: _scrollFactors,
          value: ref.watch(state.scrollFactor).round(),
          onChanged: (v) => edit((s) => s.copyWith(scrollFactor: v.toDouble())),
          defaultValue: gazeInteractiveDefaultScrollFactor.round(),
        ),
        Text('Keyboard', style: Theme.of(context).textTheme.titleLarge),
        _SliderCard(
          title: 'Dwell time',
          description: 'How long (ms) the box needs to close in on a keyboard key or keyboard button; typing usually wants it shorter than for buttons.',
          values: _dwellTimes,
          value: ref.watch(state.keyboardDuration),
          onChanged: (v) => edit((s) => s.copyWith(keyboardDuration: v)),
          defaultValue: gazeInteractiveDefaultDuration,
        ),
        SectionCard(
          title: 'Key colors',
          description:
              'Accent of the keyboard: special keys and the submit button use it in full, normal keys in a faded form. '
              'The delete and disabled colors on offer are derived from the accent, so they always fit it; your choice stays when you change the accent. '
              'The preview shows the keys in the current colors; open any keyboard to see them for real.',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: ExampleTheme.spaceM,
            children: [
              _SwatchGroup(
                label: 'Accent',
                route: _route,
                colors: ExampleTheme.keyboardAccents,
                selected: ref.watch(keyboardAccentProvider),
                onChanged: (index) => ref.read(keyboardAccentProvider.notifier).set(ExampleTheme.keyboardAccents[index]),
              ),
              // Two halves of three slots each: all swatches line up with the six accent slots above; a line marks the seam.
              Row(
                children: [
                  Expanded(
                    child: _SwatchGroup(
                      label: 'Delete',
                      route: _route,
                      colors: ref.watch(keyboardDestructiveColorsProvider),
                      selected: ref.watch(keyboardDestructiveColorProvider),
                      onChanged: (index) => ref.read(keyboardDestructiveIndexProvider.notifier).set(index),
                      endDivider: true,
                    ),
                  ),
                  Expanded(
                    child: _SwatchGroup(
                      label: 'Disabled',
                      route: _route,
                      colors: ref.watch(keyboardDisabledColorsProvider),
                      selected: ref.watch(keyboardDisabledColorProvider),
                      onChanged: (index) => ref.read(keyboardDisabledIndexProvider.notifier).set(index),
                    ),
                  ),
                ],
              ),
              const KeyboardThemePreview(),
            ],
          ),
        ),
        KeyboardSizeControls(route: _route),
        _SliderCard(
          title: 'Click volume',
          description: 'Volume of the click the keyboard keys and keyboard buttons play when selected (other buttons are silent); 0 turns it off.',
          values: [for (final volume in GazeClickSoundVolume.values) volume.value],
          value: ref.watch(state.clickSoundVolume),
          onChanged: (v) => editAndPreviewSound((s) => s.copyWith(clickSoundVolume: v)),
          defaultValue: gazeInteractiveDefaultClickSoundVolume,
        ),
        SectionCard(
          title: 'Click sound',
          description: 'Which click the keyboard keys play. You hear it right away when you change volume or sound.',
          child: GazeToggleButtons(
            route: _route,
            buttons: [
              for (final type in GazeClickSoundType.values)
                GazeToggleButton(
                  active: soundType == type.name,
                  label: Text(type.name),
                  onTap: () => editAndPreviewSound((s) => s.copyWith(clickSoundType: type.name)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A caption over a row of equal slots, one [ColorSwatchButton] centered in each; [selected] is one of [colors] and [onChanged] gets the index of the
/// tapped one.
///
/// Every slot takes an equal share of the width, so groups with the same slot count line up. The swatch shrinks (down to a minimum) when a slot is
/// narrower than a full swatch; the caption starts at the left edge of the first swatch. The swatches are shown lightest first (as seen on the card, so
/// translucent ones count as darker); [onChanged] still reports the index into [colors]. The tapped ARGB value is mapped back to that index (compared as
/// ARGB, not as [Color]), so a color that is not an exact match can never produce a negative index. With [endDivider] a thin vertical line is painted over
/// the right edge of the swatch row, which takes no layout width.
class _SwatchGroup extends StatelessWidget {
  const _SwatchGroup({
    required this.label,
    required this.route,
    required this.colors,
    required this.selected,
    required this.onChanged,
    this.endDivider = false,
  });

  final String label;
  final String route;
  final List<Color> colors;
  final Color selected;
  final ValueChanged<int> onChanged;
  final bool endDivider;

  /// Smallest swatch diameter when the slots get narrow.
  static const double _minSwatchSize = 24;

  @override
  Widget build(BuildContext context) {
    final argbs = [for (final color in colors) color.toARGB32()];
    // Lightness as seen on the card; List.sort is not stable, so ties fall back to the original index.
    final lightness = [for (final color in colors) Color.alphaBlend(color, ExampleTheme.surface).computeLuminance()];
    final order = [for (var i = 0; i < colors.length; i++) i]
      ..sort((a, b) {
        final byLightness = lightness[b].compareTo(lightness[a]);
        return byLightness != 0 ? byLightness : a.compareTo(b);
      });
    final selectedArgb = selected.toARGB32();
    return LayoutBuilder(
      builder: (context, constraints) {
        final slotWidth = constraints.maxWidth / colors.length;
        // One swatch size for every slot, and the caption inset: half of what a slot has left around the button, plus the ring and gap around the circle.
        final swatchSize = (slotWidth - ColorSwatchButton.ringExtent).clamp(_minSwatchSize, ColorSwatchButton.defaultSize);
        final captionInset = (slotWidth - swatchSize - ColorSwatchButton.ringExtent) / 2 + ColorSwatchButton.circleInset;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Padding(
              padding: EdgeInsets.only(left: captionInset),
              child: Text(label, style: ExampleTheme.caption),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Row(
                  children: [
                    for (final i in order)
                      Expanded(
                        child: Center(
                          child: ColorSwatchButton(
                            route: route,
                            argb: argbs[i],
                            isSelected: argbs[i] == selectedArgb,
                            onTap: () => onChanged(i),
                            swatchSize: swatchSize,
                          ),
                        ),
                      ),
                  ],
                ),
                if (endDivider)
                  Positioned(
                    right: -0.5,
                    top: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: SizedBox(width: 1, child: ColoredBox(color: ExampleTheme.textMuted.withValues(alpha: 0.3))),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// A card with a title, a description and a [GazeSlider] over [values].
class _SliderCard extends StatelessWidget {
  const _SliderCard({required this.title, required this.description, required this.values, required this.value, required this.onChanged, this.defaultValue});

  final String title;
  final String description;
  final List<int> values;
  final int value;
  final ValueChanged<int> onChanged;

  /// The package default; with it its step shows a reset icon while the value differs, and selecting that step goes back to it.
  final int? defaultValue;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      description: description,
      child: GazeSlider(
        route: SettingsPage._route,
        values: values,
        value: value,
        onChanged: onChanged,
        stepBuilder: sliderValueLabel,
        defaultValue: defaultValue,
      ),
    );
  }
}
