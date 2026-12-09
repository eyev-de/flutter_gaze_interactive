//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../navigation/example_page.dart';
import '../state/debug_providers.dart';
import '../theme/example_theme.dart';
import '../widgets/color_swatches.dart';
import '../widgets/gaze_page.dart';
import '../widgets/section_card.dart';
import '../widgets/slider_value_label.dart';

/// Pointer & Snap: the pointer type (passive / history), a reset to the default style and the pointer style controls
/// (center dot, color, transparency, size, border width).
class PointerSnapPage extends ConsumerWidget {
  const PointerSnapPage({super.key});

  static final String _route = ExamplePage.pointerSnap.route;

  /// The package's default pointer style: the target of the sliders' reset arrows.
  static const GazePointerStyle _default = GazeSettings.defaultPointerStyle;

  /// Demo colors of the pointer, the package default (`GazeSettings.defaultPointerStyle`) first.
  static final List<int> _pointerColors = [GazeSettings.defaultPointerStyle.colorArgb!, 0xFF2979FF, 0xFF00E676, 0xFFFF5252, 0xFFFFFFFF];

  /// Ring diameters offered by the size slider (the package default of 55 px is one of them) and the border widths of the border slider.
  static const List<int> _sizes = [20, 30, 40, 55, 70];
  static const List<int> _borderWidths = [1, 2, 3, 4, 6, 8, 10];

  /// Opacity steps of the transparency slider in percent.
  static const List<int> _opacities = [20, 40, 60, 80, 100];

  /// Below this width the pointer style heading and its reset button are stacked instead of side by side.
  static const double _narrowWidth = 480;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.read(gazeInteractiveProvider);
    final type = ref.watch(debugGazePointerTypeProvider);
    final style = ref.watch(state.pointerStyleSetting);
    final borderWidths = _borderWidths.where((w) => w <= style.size / 2).toList();
    // Changes go through the settings controller: they persist and the pointer redraws live.
    void edit(GazePointerStyle Function(GazePointerStyle current) change) =>
        ref.read(state.settings.notifier).edit((s) => s.copyWith(pointerStyle: change(s.pointerStyle)));
    final typeNotifier = ref.read(debugGazePointerTypeProvider.notifier);
    return GazePage(
      route: _route,
      title: 'Pointer & Snap',
      children: [
        SectionCard(
          title: 'Pointer type',
          description: 'Passive: a ring that morphs into the snap box. History: a fading trail of the last gaze points (while the snap is off).',
          child: GazeToggleButtons(
            route: _route,
            buttons: [
              GazeToggleButton(active: type == GazePointerType.passive, label: const Text('Passive'), onTap: () => typeNotifier.set(GazePointerType.passive)),
              GazeToggleButton(active: type == GazePointerType.history, label: const Text('History'), onTap: () => typeNotifier.set(GazePointerType.history)),
            ],
          ),
        ),
        // The heading carries the reset: it only does something once the style differs from the package default.
        LayoutBuilder(
          builder: (context, constraints) {
            final heading = Text('Pointer style', style: Theme.of(context).textTheme.titleLarge);
            final reset = _ResetStyleButton(
              route: _route,
              enabled: style != GazeSettings.defaultPointerStyle,
              onReset: () => edit((_) => GazeSettings.defaultPointerStyle),
            );
            // The button does not fit next to the heading on a phone: it goes below it (and shrinks to the width if that is even less).
            if (constraints.maxWidth < _narrowWidth) {
              return Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: ExampleTheme.spaceS, children: [heading, reset]);
            }
            return Row(
              children: [
                Expanded(child: heading),
                reset,
              ],
            );
          },
        ),
        SectionCard(
          title: 'Center dot',
          description: 'Shows a small dot in the middle of the pointer ring and on the real gaze point inside the snap box, so you see exactly where you look.',
          trailing: GazeSwitchButton(
            route: _route,
            value: style.centerDot,
            onChanged: (v) => edit((s) => s.copyWith(centerDot: v)),
            properties: GazeSwitchButtonProperties(
              labelTextStyle: const TextStyle(fontSize: 10),
              activeColor: ExampleTheme.accent,
              inactiveColor: ExampleTheme.off,
              backgroundColor: ExampleTheme.surface,
              // Round like the switch on the Buttons page.
              borderRadius: const BorderRadius.all(Radius.circular(40)),
            ),
          ),
        ),
        SectionCard(
          title: 'Color',
          description: 'Color of the pointer ring and of the snap box.',
          child: ColorSwatches(
            route: _route,
            colors: _pointerColors,
            selected: style.colorArgb,
            onChanged: (argb) => edit((s) => s.copyWith(colorArgb: () => argb)),
          ),
        ),
        SectionCard(
          title: 'Transparency',
          description: 'How opaque the pointer ring is while it moves, in percent.',
          child: _StepSlider(
            route: _route,
            // Steps of 20: tens are too close together to tell apart on the pointer.
            values: _opacities,
            value: (style.opacity * 100).round(),
            onChanged: (v) => edit((s) => s.copyWith(opacity: v / 100)),
            stepBuilder: sliderValueLabel,
            defaultValue: (_default.opacity * 100).round(),
          ),
        ),
        SectionCard(
          title: 'Size',
          description: 'Diameter of the pointer ring in px.',
          child: _StepSlider(
            route: _route,
            values: _sizes,
            value: style.size.round(),
            onChanged: (v) => edit((s) => s.copyWith(size: v.toDouble())),
            stepBuilder: sliderValueLabel,
            defaultValue: _default.size.round(),
          ),
        ),
        SectionCard(
          title: 'Border width',
          description: 'Thickness of the ring in px; half of the size or more makes it a filled dot.',
          child: _StepSlider(
            route: _route,
            values: borderWidths,
            value: style.borderWidth.round(),
            onChanged: (v) => edit((s) => s.copyWith(borderWidth: v.toDouble())),
            stepBuilder: sliderValueLabel,
            defaultValue: borderWidths.contains(_default.borderWidth.round()) ? _default.borderWidth.round() : null,
          ),
        ),
      ],
    );
  }
}

/// Resets the pointer style to the package default; inert and dimmed while the style already is the default.
class _ResetStyleButton extends StatelessWidget {
  const _ResetStyleButton({required this.route, required this.enabled, required this.onReset});

  final String route;
  final bool enabled;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    // A big gaze target like the other controls: a fixed 72 px high pill, the label centred in it.
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: SizedBox(
        width: 300,
        height: 72,
        child: GazeButton(
          onTap: enabled ? onReset : null,
          color: ExampleTheme.surface,
          properties: GazeButtonProperties(route: route, gazeInteractive: enabled, borderRadius: BorderRadius.circular(36), innerPadding: EdgeInsets.zero),
          child: SizedBox.expand(
            // Scales down instead of overflowing where the button gets less than its width (narrow windows, tests).
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 10,
                  children: [
                    Icon(Icons.restart_alt, color: ExampleTheme.text, size: 28),
                    Text('Reset to default', style: ExampleTheme.buttonLabel()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A slider of [values] whose steps keep their size (56 px) but shrink where the card is too narrow for all of them.
class _StepSlider extends StatelessWidget {
  const _StepSlider({required this.route, required this.values, required this.value, required this.onChanged, required this.stepBuilder, this.defaultValue});

  final String route;
  final List<int> values;
  final int value;
  final ValueChanged<int> onChanged;
  final GazeSliderStepBuilder stepBuilder;
  final int? defaultValue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const sizes = GazeSliderSizes();
        // The steps plus the room of the enlarged selected step have to fit into the width.
        final fitted = constraints.hasBoundedWidth ? constraints.maxWidth / (values.length + GazeSliderSizes.selectedScale - 1) : sizes.stepSize;
        final stepSize = math.max(0.0, math.min(sizes.stepSize, fitted));
        final scale = stepSize / sizes.stepSize;
        return GazeSlider(
          route: route,
          values: values,
          value: value,
          onChanged: onChanged,
          stepBuilder: stepBuilder,
          defaultValue: defaultValue,
          sizes: sizes.copyWith(
            stepSize: stepSize,
            labelFontSize: sizes.labelFontSize * scale,
            selectedLabelFontSize: sizes.selectedLabelFontSize * scale,
            selectedIconSize: sizes.selectedIconSize * scale,
          ),
        );
      },
    );
  }
}
