//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';

/// What a `GazeKey` shows and inserts: one [GazeKeyLabel] for every state of the keyboard, or [GazeKeyVariants] that change with shift and signs.
@immutable
sealed class GazeKeyContent {
  const GazeKeyContent();

  /// Whether the first two variants are drawn on top of each other while the signs layer is off (see [GazeKeyVariants.stacked]).
  bool get stacked => false;

  /// The label shown (and inserted) while [shift] and [signs] are active.
  GazeKeyLabel labelFor({required bool shift, required bool signs});

  /// Whether the key has nothing to draw in this state: it is a spacer cell that takes its space but renders no button.
  ///
  /// A stacked key is never blank outside the signs layer.
  bool isBlankFor({required bool shift, required bool signs}) => !(stacked && !signs) && labelFor(shift: shift, signs: signs).isBlank;
}

/// One thing drawn on a key: a [GazeKeyText], a [GazeKeyIcon] or [blank].
sealed class GazeKeyLabel extends GazeKeyContent {
  const GazeKeyLabel();

  /// A label without anything to draw: a key or layer that has it renders as a spacer.
  static const GazeKeyLabel blank = GazeKeyText('');

  @override
  GazeKeyLabel labelFor({required bool shift, required bool signs}) => this;

  /// Whether there is nothing to draw.
  bool get isBlank;
}

/// A text label, for example a letter, a sign or `ctrl`.
///
/// Shown alone on a key (not as a variant), a single shiftable letter is upper case while shift is active.
final class GazeKeyText extends GazeKeyLabel {
  /// Creates a label that shows (and inserts) [text]; an empty [text] is [GazeKeyLabel.blank].
  const GazeKeyText(this.text);

  /// The shown and inserted text.
  final String text;

  @override
  bool get isBlank => text.isEmpty;

  @override
  bool operator ==(Object other) => other is GazeKeyText && other.text == text;

  @override
  int get hashCode => Object.hash(GazeKeyText, text);

  @override
  String toString() => 'GazeKeyText($text)';
}

/// An icon label. It inserts nothing, except `Icons.space_bar` (a space).
final class GazeKeyIcon extends GazeKeyLabel {
  /// Creates a label that shows [icon].
  const GazeKeyIcon(this.icon);

  /// The shown icon.
  final IconData icon;

  @override
  bool get isBlank => false;

  @override
  bool operator ==(Object other) => other is GazeKeyIcon && other.icon == icon;

  @override
  int get hashCode => Object.hash(GazeKeyIcon, icon);

  @override
  String toString() => 'GazeKeyIcon(${icon.codePoint.toRadixString(16)})';
}

/// The labels of a key for the shift and signs state: [normal] and [shift], and on mobile keyboards [signs] and [signsShift] for the signs layer.
final class GazeKeyVariants extends GazeKeyContent {
  /// Creates the variants of a key. Without [signs] / [signsShift] the key keeps its [normal] / [shift] label in the signs layer.
  const GazeKeyVariants({required this.normal, required this.shift, GazeKeyLabel? signs, GazeKeyLabel? signsShift, this.stacked = false})
    : signs = signs ?? normal,
      signsShift = signsShift ?? shift;

  /// Creates text variants: `GazeKeyVariants.chars('q', 'Q', '1', '[')`; an empty string is a blank layer.
  ///
  /// Without [signs] and [signsShift] the key keeps its [normal] / [shift] text in the signs layer.
  factory GazeKeyVariants.chars(String normal, String shift, [String? signs, String? signsShift]) {
    assert((signs == null) == (signsShift == null), 'signs and signsShift are given together');
    return GazeKeyVariants(
      normal: GazeKeyText(normal),
      shift: GazeKeyText(shift),
      signs: signs == null ? null : GazeKeyText(signs),
      signsShift: signsShift == null ? null : GazeKeyText(signsShift),
    );
  }

  /// Creates text variants like [GazeKeyVariants.chars] that are [stacked]: `GazeKeyVariants.stackedChars('.', ',')` draws both on one key.
  factory GazeKeyVariants.stackedChars(String normal, String shift, [String? signs, String? signsShift]) {
    assert((signs == null) == (signsShift == null), 'signs and signsShift are given together');
    return GazeKeyVariants(
      normal: GazeKeyText(normal),
      shift: GazeKeyText(shift),
      signs: signs == null ? null : GazeKeyText(signs),
      signsShift: signsShift == null ? null : GazeKeyText(signsShift),
      stacked: true,
    );
  }

  /// Creates icon variants: `GazeKeyVariants.icons(Icons.arrow_upward, Icons.arrow_upward_rounded)`.
  ///
  /// Without [signs] and [signsShift] the key keeps its [normal] / [shift] icon in the signs layer.
  factory GazeKeyVariants.icons(IconData normal, IconData shift, [IconData? signs, IconData? signsShift]) {
    assert((signs == null) == (signsShift == null), 'signs and signsShift are given together');
    return GazeKeyVariants(
      normal: GazeKeyIcon(normal),
      shift: GazeKeyIcon(shift),
      signs: signs == null ? null : GazeKeyIcon(signs),
      signsShift: signsShift == null ? null : GazeKeyIcon(signsShift),
    );
  }

  /// The label without shift and signs.
  final GazeKeyLabel normal;

  /// The label while shift (or caps lock) is active.
  final GazeKeyLabel shift;

  /// The label of the signs layer.
  final GazeKeyLabel signs;

  /// The label of the signs layer while shift is active.
  final GazeKeyLabel signsShift;

  /// Whether [normal] is drawn at the bottom and [shift] on top of it, on one key, while the signs layer is off (shift shows the top one alone).
  @override
  final bool stacked;

  @override
  GazeKeyLabel labelFor({required bool shift, required bool signs}) {
    if (signs) return shift ? signsShift : this.signs;
    return shift ? this.shift : normal;
  }

  @override
  bool operator ==(Object other) =>
      other is GazeKeyVariants &&
      other.normal == normal &&
      other.shift == shift &&
      other.signs == signs &&
      other.signsShift == signsShift &&
      other.stacked == stacked;

  @override
  int get hashCode => Object.hash(normal, shift, signs, signsShift, stacked);

  @override
  String toString() => 'GazeKeyVariants($normal, $shift, $signs, $signsShift${stacked ? ', stacked' : ''})';
}
