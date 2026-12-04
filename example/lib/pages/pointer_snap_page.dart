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
import '../widgets/gaze_page.dart';
import '../widgets/section_card.dart';
import '../widgets/slider_value_label.dart';

/// Pointer & Snap: the pointer type (passive / history), a reset to the default style and the pointer style controls
/// (center dot, color, transparency, size, border width).
class PointerSnapPage extends ConsumerWidget {
  const PointerSnapPage({super.key});

  static final String _route = ExamplePage.pointerSnap.route;

  /// Ring diameters offered by the size slider (the package default of 55 px is one of them) and the border widths of the border slider.
  static const List<int> _sizes = [20, 30, 40, 55, 70];
  static const List<int> _borderWidths = [1, 2, 3, 4, 6, 8, 10];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.read(gazeInteractiveProvider);
    final type = ref.watch(debugGazePointerTypeProvider);
    final style = ref.watch(state.pointerStyleSetting);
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
        Row(
          children: [
            Expanded(child: Text('Pointer style', style: Theme.of(context).textTheme.titleLarge)),
            _ResetStyleButton(route: _route, enabled: style != GazeSettings.defaultPointerStyle, onReset: () => edit((_) => GazeSettings.defaultPointerStyle)),
          ],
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
              inactiveColor: ExampleTheme.textMuted,
              backgroundColor: ExampleTheme.surface,
            ),
          ),
        ),
        SectionCard(
          title: 'Color',
          description: 'Color of the pointer ring and of the snap box.',
          child: _ColorSwatches(
            route: _route,
            colorArgb: style.colorArgb,
            onChanged: (argb) => edit((s) => s.copyWith(colorArgb: () => argb)),
          ),
        ),
        SectionCard(
          title: 'Transparency',
          description: 'How opaque the pointer ring is while it moves, in percent.',
          child: GazeSlider.range(
            route: _route,
            min: 20,
            max: 100,
            step: 10,
            value: (style.opacity * 100).round(),
            onChanged: (v) => edit((s) => s.copyWith(opacity: v / 100)),
            stepBuilder: sliderValueLabel,
          ),
        ),
        SectionCard(
          title: 'Size',
          description: 'Diameter of the pointer ring in px.',
          child: GazeSlider(
            route: _route,
            values: _sizes,
            value: style.size.round(),
            onChanged: (v) => edit((s) => s.copyWith(size: v.toDouble())),
            stepBuilder: sliderValueLabel,
          ),
        ),
        SectionCard(
          title: 'Border width',
          description: 'Thickness of the ring in px; half of the size or more makes it a filled dot.',
          child: GazeSlider(
            route: _route,
            values: _borderWidths.where((w) => w <= style.size / 2).toList(),
            value: style.borderWidth.round(),
            onChanged: (v) => edit((s) => s.copyWith(borderWidth: v.toDouble())),
            stepBuilder: sliderValueLabel,
          ),
        ),
      ],
    );
  }
}

/// A row of round color swatches as gaze buttons. The first one is the package default color.
class _ColorSwatches extends StatelessWidget {
  const _ColorSwatches({required this.route, required this.colorArgb, required this.onChanged});

  final String route;
  final int? colorArgb;
  final ValueChanged<int?> onChanged;

  static const double _size = 56;

  /// Demo colors of the pointer, the package default (`GazeSettings.defaultPointerStyle`) first.
  static final List<int> _colors = [GazeSettings.defaultPointerStyle.colorArgb!, 0xFF2979FF, 0xFF00E676, 0xFFFF5252, 0xFFFFFFFF];

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [for (final argb in _colors) _swatch(argb)]);
  }

  Widget _swatch(int argb) {
    final selected = argb == colorArgb;
    final color = Color(argb);
    // Outer ring in the accent color with a gap to the swatch, so the selection reads on every color.
    return Container(
      width: _size + 12,
      height: _size + 12,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: selected ? ExampleTheme.accent : Colors.transparent, width: 3),
      ),
      child: GazeButton(
        onTap: selected ? null : () => onChanged(argb),
        properties: GazeButtonProperties(
          route: route,
          gazeInteractive: !selected,
          borderRadius: BorderRadius.circular(_size / 2),
          innerPadding: EdgeInsets.zero,
        ),
        // Sized explicitly: GazeButton hands its child loose constraints, and an empty DecoratedBox would collapse to nothing.
        child: SizedBox.square(
          dimension: _size,
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: selected ? Center(child: Icon(Icons.check, color: color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white, size: 28)) : null,
          ),
        ),
      ),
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
