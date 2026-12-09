//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../../state/debug_providers.dart';
import '../../theme/example_theme.dart';

/// A key of the preview: its tile [color] and the content color on it, derived exactly like the keyboard does (see `GazeKey` and
/// `GazeKeyboardUtilityBaseButton`).
class _KeyLook {
  const _KeyLook(this.color, this.onColor);

  /// A normal key or utility button: the faded accent, with the contrast color of the library as content.
  factory _KeyLook.normal(GazeTheme theme) => _KeyLook._contrast(
    // Same fade as the keyboard keys (40 % accent).
    theme.accent.withValues(alpha: 0.4),
    theme,
  );

  /// A disabled key: [GazeTheme.disabledButton] with [GazeTheme.disabledContent].
  factory _KeyLook.disabled(GazeTheme theme) => _KeyLook(theme.disabledButton, theme.disabledContent);

  /// The delete utility button: [GazeTheme.destructive], with the contrast color of the library as content.
  factory _KeyLook.destructive(GazeTheme theme) => _KeyLook._contrast(theme.destructive, theme);

  factory _KeyLook._contrast(Color color, GazeTheme theme) => _KeyLook(color, theme.contentOn(color));

  final Color color;
  final Color onColor;
}

/// The key theme of the example: the same one the real keyboards use.
GazeTheme _previewTheme(WidgetRef ref) => ref.watch(keyboardGazeThemeProvider);

/// Live preview of the key sizes in the chosen key color: a disabled key, a key with a label and a key with an icon.
/// Each key (key font / key icon) resolves "auto" with the same [GazeKeyboardKeySizing] helpers the real keyboard uses.
class KeyboardKeysPreview extends StatelessWidget {
  const KeyboardKeysPreview({super.key});

  @override
  Widget build(BuildContext context) => const _PreviewTile(children: [_KeysGroup()]);
}

/// Live preview of the utility button sizes: a button with an icon over a label and the delete button (utility font / utility icon).
class KeyboardUtilityPreview extends StatelessWidget {
  const KeyboardUtilityPreview({super.key});

  @override
  Widget build(BuildContext context) => const _PreviewTile(children: [_UtilityGroup()]);
}

/// Preview of the keyboard theme: the disabled, label, icon, utility and delete keys, colored like the real keyboard in the current key color.
class KeyboardThemePreview extends StatelessWidget {
  const KeyboardThemePreview({super.key});

  @override
  Widget build(BuildContext context) => const _PreviewTile(children: [_KeysGroup(), _UtilityGroup()]);
}

/// The normal keys: disabled, with a label and with an icon.
class _KeysGroup extends ConsumerWidget {
  const _KeysGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keyFont = ref.watch(gazeKeyboardFontSizeProvider);
    final keyIcon = ref.watch(gazeKeyboardIconSizeProvider);
    final theme = _previewTheme(ref);
    final normal = _KeyLook.normal(theme);
    final disabled = _KeyLook.disabled(theme);
    return _PreviewGroup(
      label: 'Keys',
      children: [
        _Captioned(
          caption: 'Disabled',
          child: _LabelKey(look: disabled, fontSize: keyFont),
        ),
        _Captioned(
          caption: 'Label',
          child: _LabelKey(look: normal, fontSize: keyFont),
        ),
        _Captioned(
          caption: 'Icon',
          child: _PreviewKey(
            color: normal.color,
            builder: (c) => Icon(Icons.space_bar, color: normal.onColor, size: keyIcon > 0 ? keyIcon : GazeKeyboardKeySizing.optimalIconSize(c)),
          ),
        ),
      ],
    );
  }
}

/// The utility buttons: a normal one with icon and label, and the delete button.
class _UtilityGroup extends ConsumerWidget {
  const _UtilityGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final utilFont = ref.watch(gazeKeyboardUtilityFontSizeProvider);
    final utilIcon = ref.watch(gazeKeyboardUtilityIconSizeProvider);
    final theme = _previewTheme(ref);
    return _PreviewGroup(
      label: 'Utility buttons',
      children: [
        _Captioned(
          caption: 'Utility',
          child: _PreviewUtilityButton(icon: Icons.content_copy, label: 'Copy', look: _KeyLook.normal(theme), fontSize: utilFont, iconSize: utilIcon),
        ),
        _Captioned(
          caption: 'Delete',
          child: _PreviewUtilityButton(
            icon: CupertinoIcons.delete_left,
            label: 'Delete',
            look: _KeyLook.destructive(theme),
            fontSize: utilFont,
            iconSize: utilIcon,
          ),
        ),
      ],
    );
  }
}

/// A dark, inset tile with its content centred: clearly a picture of keys, not something to look at and select.
/// The [children] wrap onto further lines on narrow screens.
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
            Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.start, spacing: 32, runSpacing: 16, children: children),
          ],
        ),
      ),
    );
  }
}

/// A utility-button-shaped preview (icon stacked over a label) that mirrors how [GazeKeyboardUtilityBaseButton] resolves its auto sizes.
class _PreviewUtilityButton extends StatelessWidget {
  const _PreviewUtilityButton({required this.icon, required this.label, required this.look, required this.fontSize, required this.iconSize});

  final IconData icon;
  final String label;
  final _KeyLook look;
  final double fontSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      height: 72,
      decoration: BoxDecoration(color: look.color, borderRadius: ExampleTheme.borderRadius),
      child: LayoutBuilder(
        builder: (context, c) {
          final resolvedIcon = iconSize > 0 ? iconSize : GazeKeyboardKeySizing.optimalUtilityIconSize(c);
          final resolvedFont = fontSize > 0 ? fontSize : GazeKeyboardKeySizing.optimalUtilityFontSize(c);
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: look.onColor, size: resolvedIcon),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(color: look.onColor, fontSize: resolvedFont),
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
  const _PreviewKey({required this.color, required this.builder});

  final Color color;
  final Widget Function(BoxConstraints constraints) builder;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(color: color, borderRadius: ExampleTheme.borderRadius),
      child: LayoutBuilder(builder: (context, constraints) => Center(child: builder(constraints))),
    );
  }
}

/// A key of the preview with the label "A"; an auto [fontSize] (0) is resolved from the key's constraints like the real keyboard does.
class _LabelKey extends StatelessWidget {
  const _LabelKey({required this.look, required this.fontSize});

  final _KeyLook look;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return _PreviewKey(
      color: look.color,
      builder: (c) => Text(
        'A',
        style: TextStyle(color: look.onColor, fontSize: fontSize > 0 ? fontSize : GazeKeyboardKeySizing.optimalFontSize(c)),
      ),
    );
  }
}

/// A preview key with a small [caption] under it naming its role.
class _Captioned extends StatelessWidget {
  const _Captioned({required this.caption, required this.child});

  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        child,
        Text(caption, style: ExampleTheme.caption.copyWith(fontSize: 12)),
      ],
    );
  }
}

/// A caption over a centred, wrapping row of preview elements.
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
        Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.start, spacing: 12, runSpacing: 12, children: children),
      ],
    );
  }
}
