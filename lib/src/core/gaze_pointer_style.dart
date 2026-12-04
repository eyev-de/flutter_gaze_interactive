//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';

import 'constants.dart';

/// Smallest ring diameter (logical px) accepted by [GazePointerStyle.fromJson].
const double _minPointerSize = 20;

/// Largest ring diameter (logical px) accepted by [GazePointerStyle.fromJson] without clamping.
const double _maxPointerSize = 80;

/// The retired XXL step: a saved size up to it is clamped to [_maxPointerSize] instead of falling back to the default.
const double _retiredMaxPointerSize = 100;

/// Largest ring border width (logical px) accepted by [GazePointerStyle.fromJson].
const double _maxPointerBorderWidth = 10;

/// Look of the gaze pointer ring and of the snap highlight box that is drawn in the same style.
///
/// Shared by the in-app snap visuals of gaze_interactive (`GazePointerRing`, `SnapHighlightBox`, `GazeSnapHighlight`) and the Skyle overlay pointer, so both
/// draw exactly the same thing. The model is persistence-agnostic: it round-trips through JSON ([toJson] / [GazePointerStyle.fromJson]) but owns no prefs keys - the hosting
/// app decides where the JSON is stored.
@immutable
class GazePointerStyle {
  /// Creates a style. The defaults are the Skyle pointer defaults (pink ring, 50 px, 3 px border) with the library's default pointer opacity.
  const GazePointerStyle({this.colorArgb, this.size = 50, this.borderWidth = 3, this.opacity = gazeInteractiveDefaultPointerOpacity, this.centerDot = false});

  /// Decodes a style from [json].
  ///
  /// Lenient: missing or invalid fields fall back to the defaults, so an old or corrupt value never breaks the pointer. Accepted ranges are a size of
  /// 20..100 (everything above 80 - the retired XXL step - is clamped to 80), a border width of 1..10 and an opacity in (0, 1].
  factory GazePointerStyle.fromJson(Map<String, dynamic> json) {
    const fallback = GazePointerStyle();
    final color = json['color'];
    final size = json['size'];
    final border = json['borderWidth'];
    final opacity = json['opacity'];
    final centerDot = json['centerDot'];
    return GazePointerStyle(
      colorArgb: color is int ? color : null,
      size: size is num && size >= _minPointerSize && size <= _retiredMaxPointerSize ? min(size, _maxPointerSize).toDouble() : fallback.size,
      borderWidth: border is num && border >= 1 && border <= _maxPointerBorderWidth ? border.toDouble() : fallback.borderWidth,
      opacity: opacity is num && opacity > 0 && opacity <= 1 ? opacity.toDouble() : fallback.opacity,
      centerDot: centerDot is bool ? centerDot : fallback.centerDot,
    );
  }

  /// Decodes a style from its [toJsonString] form. A null, empty, malformed or non-object [raw] yields the default style.
  factory GazePointerStyle.fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return const GazePointerStyle();
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? GazePointerStyle.fromJson(decoded) : const GazePointerStyle();
    } catch (_) {
      return const GazePointerStyle();
    }
  }

  /// The default pointer color, used while [colorArgb] is null.
  static const Color defaultColor = Colors.pink;

  /// ARGB; null = [defaultColor].
  final int? colorArgb;

  /// Ring diameter in logical px.
  final double size;

  /// Ring border width in logical px; also the border of the snap highlight box. A border of half the [size] or more fills the ring.
  final double borderWidth;

  /// 0..1.
  final double opacity;

  /// A dot marking the exact gaze point: in the ring's center, and inside the snap highlight at the real (unsnapped) gaze while the pointer is pinned to an
  /// item.
  final bool centerDot;

  /// Diameter of the [centerDot] in logical px.
  double get centerDotDiameter => (size * 0.12).clamp(4.0, 10.0);

  /// The pointer color: [colorArgb], or [defaultColor] when that is null.
  Color get color => colorArgb != null ? Color(colorArgb!) : defaultColor;

  /// A copy with the given fields replaced. [colorArgb] is a callback so that null ("default color") can be set explicitly.
  GazePointerStyle copyWith({int? Function()? colorArgb, double? size, double? borderWidth, double? opacity, bool? centerDot}) {
    return GazePointerStyle(
      colorArgb: colorArgb != null ? colorArgb() : this.colorArgb,
      size: size ?? this.size,
      borderWidth: borderWidth ?? this.borderWidth,
      opacity: opacity ?? this.opacity,
      centerDot: centerDot ?? this.centerDot,
    );
  }

  /// The JSON form read by [GazePointerStyle.fromJson].
  Map<String, dynamic> toJson() => {'color': colorArgb, 'size': size, 'borderWidth': borderWidth, 'opacity': opacity, 'centerDot': centerDot};

  /// [toJson] encoded as a string, read by [GazePointerStyle.fromJsonString].
  String toJsonString() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is GazePointerStyle &&
      other.colorArgb == colorArgb &&
      other.size == size &&
      other.borderWidth == borderWidth &&
      other.opacity == opacity &&
      other.centerDot == centerDot;

  @override
  int get hashCode => Object.hash(colorArgb, size, borderWidth, opacity, centerDot);
}
