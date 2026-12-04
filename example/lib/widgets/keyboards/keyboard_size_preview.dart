//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../../theme/example_theme.dart';

/// Live preview of the key sizes: keys with letters (key font) and keys with icons (key icon). Each key resolves "auto" with the same
/// [GazeKeyboardKeySizing] helpers the real keyboard uses.
class KeyboardKeysPreview extends ConsumerWidget {
  const KeyboardKeysPreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keyFont = ref.watch(gazeKeyboardFontSizeProvider);
    final keyIcon = ref.watch(gazeKeyboardIconSizeProvider);
    return _PreviewTile(
      children: [
        _PreviewGroup(
          label: 'Keys with letters',
          children: [
            for (final letter in ['A', 'B'])
              _PreviewKey(
                builder: (c) => Text(
                  letter,
                  style: TextStyle(color: ExampleTheme.onAccent, fontSize: keyFont > 0 ? keyFont : GazeKeyboardKeySizing.optimalFontSize(c)),
                ),
              ),
          ],
        ),
        _PreviewGroup(
          label: 'Keys with icons',
          children: [
            for (final icon in [Icons.backspace_outlined, Icons.keyboard_tab])
              _PreviewKey(
                builder: (c) => Icon(icon, color: ExampleTheme.onAccent, size: keyIcon > 0 ? keyIcon : GazeKeyboardKeySizing.optimalIconSize(c)),
              ),
          ],
        ),
      ],
    );
  }
}

/// Live preview of the utility button sizes: buttons with an icon over a label (utility font / utility icon).
class KeyboardUtilityPreview extends ConsumerWidget {
  const KeyboardUtilityPreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final utilFont = ref.watch(gazeKeyboardUtilityFontSizeProvider);
    final utilIcon = ref.watch(gazeKeyboardUtilityIconSizeProvider);
    return _PreviewTile(
      children: [
        _PreviewGroup(
          label: 'Buttons with icon and text',
          children: [
            _PreviewUtilityButton(icon: Icons.content_copy, label: 'Copy', fontSize: utilFont, iconSize: utilIcon),
            _PreviewUtilityButton(icon: Icons.content_paste, label: 'Paste', fontSize: utilFont, iconSize: utilIcon),
          ],
        ),
      ],
    );
  }
}

/// A dark, inset tile with its content centred: clearly a picture of keys, not something to look at and select.
class _PreviewTile extends StatelessWidget {
  const _PreviewTile({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: ExampleTheme.background,
          borderRadius: ExampleTheme.borderRadius,
          border: Border.all(color: ExampleTheme.surface, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text('Preview - not selectable', style: ExampleTheme.caption),
            Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, spacing: 48, children: children),
          ],
        ),
      ),
    );
  }
}

/// A utility-button-shaped preview (icon stacked over a label) that mirrors how [GazeKeyboardUtilityBaseButton] resolves its auto sizes.
class _PreviewUtilityButton extends StatelessWidget {
  const _PreviewUtilityButton({required this.icon, required this.label, required this.fontSize, required this.iconSize});

  final IconData icon;
  final String label;
  final double fontSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      height: 72,
      decoration: BoxDecoration(color: ExampleTheme.accent, borderRadius: ExampleTheme.borderRadius),
      child: LayoutBuilder(
        builder: (context, c) {
          final resolvedIcon = iconSize > 0 ? iconSize : GazeKeyboardKeySizing.optimalUtilityIconSize(c);
          final resolvedFont = fontSize > 0 ? fontSize : GazeKeyboardKeySizing.optimalUtilityFontSize(c);
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: ExampleTheme.onAccent, size: resolvedIcon),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(color: ExampleTheme.onAccent, fontSize: resolvedFont),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A small key-shaped box that reports its constraints to [builder], so the preview content can be auto-sized exactly like a real key.
class _PreviewKey extends StatelessWidget {
  const _PreviewKey({required this.builder});

  final Widget Function(BoxConstraints constraints) builder;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(color: ExampleTheme.accent, borderRadius: ExampleTheme.borderRadius),
      child: LayoutBuilder(builder: (context, constraints) => Center(child: builder(constraints))),
    );
  }
}

/// A caption over a centred row of preview elements.
class _PreviewGroup extends StatelessWidget {
  const _PreviewGroup({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text(label, style: ExampleTheme.caption),
        Row(mainAxisSize: MainAxisSize.min, spacing: 12, children: children),
      ],
    );
  }
}
