//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dwell_group.dart';
import '../../core/extensions.dart';
import '../../theme/gaze_theme.dart';
import '../../widgets/button/button.dart';
import '../gaze_keyboard_state.dart';
import '../sizes/gaze_keyboard_computed_sizes.provider.dart';
import '../sizes/gaze_keyboard_key_sizing.dart';
import '../sizes/gaze_keyboard_size_constants.dart';
import '../sizes/gaze_keyboard_size_settings.provider.dart';
import 'gaze_key_content.dart';
import 'gaze_key_press.dart';
import 'gaze_key_type.enum.dart';
import 'gaze_key_variant.dart';

/// A key of the gaze keyboard: a [GazeButton] that inserts its content (or acts as shift, enter, close, ...) once its dwell completed.
class GazeKey extends ConsumerWidget {
  /// Creates a key that shows [content] and acts according to [type].
  GazeKey({
    super.key,
    required this.content,
    required this.keyboardState,
    this.type = GazeKeyType.none,
    this.widthRatio = 1,
    this.heightRatio = 1,
    this.altStr,
    this.ctrlStr,
    this.onBack,
    this.colors = const [],
    this.stacked = false,
    this.dwellMs,
    this.color,
    this.accent = false,
  });

  /// What the key shows and inserts: a [String], a list of variants (letter, shifted letter, sign, shifted sign), an [IconData] or a [Text].
  final Object content;

  /// The special function of the key; [GazeKeyType.none] for a plain character key.
  final GazeKeyType type;

  /// The keyboard the key belongs to and edits.
  final GazeKeyboardState keyboardState;

  /// Currently unused.
  final String? altStr;

  /// Currently unused.
  final String? ctrlStr;

  /// Width of the key relative to the other keys of its row (flex factor, rounded).
  final double widthRatio;

  /// Currently unused.
  final double heightRatio;

  /// Currently unused.
  final void Function(BuildContext)? onBack;

  /// color of the tile depending on the respective content (same index)
  final List<Color?> colors;

  /// color of the tile regardless of the state; `null` = the accent of the [GazeTheme] (faded, or full with [accent])
  final Color? color;

  /// Whether the tile uses the full [GazeTheme.accent] instead of its faded form (ignored when [color] is set).
  final bool accent;

  /// Enables the content of the first two characters to be displayed on top of each other on a tile (no signs)
  final bool stacked;

  /// Dwell time override of this key in ms; `null` = the keyboard dwell time ([GazeDwellGroup.keyboard]) applies.
  final int? dwellMs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Determine if this key should change in appearance according to shift / caps lock state
    final shift = ref.watch(keyboardState.shiftStateProvider);
    final capsLock = ref.watch(keyboardState.capsLockStateProvider);
    // Current shift / caps lock state
    final shiftState = shift ^ capsLock;
    final signsState = ref.watch(keyboardState.signsStateProvider);
    final changeColor = type == GazeKeyType.caps && capsLock || type == GazeKeyType.shift && shift;
    final widgetColor = gazeKeyVariantColor(colors: colors, signs: signsState, shift: shiftState);
    final gazeTheme = GazeTheme.of(context);
    final tileColor = color ?? (accent ? gazeTheme.accent : gazeTheme.accent.disabled);
    final defaultColor = type.defaultColor(customColor: Theme.of(context).primaryColor, fallbackColor: widgetColor ?? tileColor);

    // if disabled -> keyboard buttons should not be clickable (gaze interactive)
    final disabled = ref.watch(keyboardState.disableStateProvider);

    // Persisted, user-adjustable size of the characters / icons shown on the keys.
    // A value of 0 means "auto" -> resolved per key from its box further below.
    final fontSize = ref.watch(gazeKeyboardFontSizeProvider);
    final iconSize = ref.watch(gazeKeyboardIconSizeProvider);

    final baseColor = changeColor ? Theme.of(context).primaryColor : defaultColor;
    final baseDisabledColor = type.defaultColor(customColor: gazeTheme.accent.background, fallbackColor: Colors.black);
    final finalBackgroundColor = disabled ? baseDisabledColor : baseColor;

    // Whether this cell renders a button depends only on the content/state, not on
    // the size, so probe with the baseline sizes to detect blank (spacer) cells.
    final probe = _content(
      context,
      shiftState,
      signsState,
      finalBackgroundColor,
      disabled,
      gazeInteractiveDefaultKeyboardFontSize,
      gazeInteractiveDefaultKeyboardIconSize,
    );
    if (probe is Container) return Flexible(flex: widthRatio.round(), child: probe); // This is just blank space
    return Flexible(
      flex: widthRatio.round(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: GazeButton(
          color: finalBackgroundColor,
          properties: GazeButtonProperties(
            innerPadding: EdgeInsets.zero,
            route: keyboardState.route,
            animationDuration: dwellMs,
            dwellGroup: GazeDwellGroup.keyboard,
            reselectable: true,
            gazeInteractive: disabled == false,
            withSound: type != GazeKeyType.close,
            // Fire on pointer-down so fast typing (pointer already moving to the next key) never loses a press. Close pops the keyboard, firing it
            // on down would deliver the pointer-up to whatever lies underneath.
            activateOnPointerDown: type != GazeKeyType.close,
          ),
          onTap: disabled ? null : () => _onPressed(ref, context),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // A configured size > 0 wins; otherwise auto-size to this key's box.
              // Stacked keys draw two characters on top of each other, so they
              // get a font size budgeted for two lines instead of one.
              final resolvedFontSize = fontSize > 0
                  ? fontSize
                  : (stacked ? GazeKeyboardKeySizing.optimalStackedFontSize(constraints) : GazeKeyboardKeySizing.optimalFontSize(constraints));
              final resolvedIconSize = iconSize > 0 ? iconSize : GazeKeyboardKeySizing.optimalIconSize(constraints);
              // Publish the resolved sizes so widgets outside the keyboard can match it without re-deriving the calculation.
              // Only regular (non-stacked) keys represent the normal character size; stacked keys use a smaller two-line font.
              if (!stacked) ref.read(gazeKeyboardComputedFontSizeProvider.notifier).publish(resolvedFontSize);
              ref.read(gazeKeyboardComputedIconSizeProvider.notifier).publish(resolvedIconSize);
              return _content(context, shiftState, signsState, finalBackgroundColor, disabled, resolvedFontSize, resolvedIconSize);
            },
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, bool shift, bool signs, Color backgroundColor, bool disabled, double fontSize, double iconSize) => buildGazeKeyContent(
    context,
    content: content,
    shift: shift,
    keyboardState: keyboardState,
    signs: signs,
    type: type,
    stacked: stacked,
    backgroundColor: backgroundColor,
    disabled: disabled,
    fontSize: fontSize,
    iconSize: iconSize,
  );

  void _onPressed(WidgetRef ref, BuildContext context) {
    // Re-read at fire time: the closure outlives the build it was created in (a press fires on pointer-down, rapid presses can land
    // within one frame after shift auto-release), so build-time captures would be stale.
    final shiftState = ref.read(keyboardState.shiftStateProvider) ^ ref.read(keyboardState.capsLockStateProvider);
    final signsState = ref.read(keyboardState.signsStateProvider);
    final data = gazeKeyPressedData(content: content, type: type, keyboardState: keyboardState, shift: shiftState, signs: signsState);
    applyGazeKeyPress(ref, context, keyboardState, type, data);
  }

  /// Based on the shift and signs key the correct ios key will be chosen.
  @visibleForTesting
  static dynamic getIOSKey({required List<dynamic> list, required bool signs, required bool shift}) => gazeKeyVariant(list: list, signs: signs, shift: shift);

  /// Based on the shift and signs key the correct ios key color will be chosen.
  @visibleForTesting
  static Color? getIOSKeyColor({required List<Color?> colors, required bool signs, required bool shift}) =>
      gazeKeyVariantColor(colors: colors, signs: signs, shift: shift);
}
