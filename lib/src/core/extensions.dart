//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//
import 'dart:math';

import 'package:flutter/material.dart';
import '../theme/gaze_theme.dart';

/// Bounds measuring for a [GlobalKey].
extension GlobalKeyExtension on GlobalKey {
  /// Global paint bounds of the widget under this key, or null when they cannot be determined (not mounted, not laid out, or the render tree
  /// throws while resolving the transform: an offstage route whose ancestors were never laid out, a sliver child whose ancestor reads a missing
  /// `size` in `applyPaintTransform`, ...). Never throws; called per element on every gaze sweep, so it logs nothing.
  Rect? get globalPaintBounds {
    try {
      final renderObject = currentContext?.findRenderObject() as RenderBox?;
      final translation = renderObject?.getTransformTo(null).getTranslation();
      if (translation != null && renderObject != null && renderObject.hasSize && currentState != null && currentState!.mounted) {
        return renderObject.paintBounds.shift(Offset(translation.x, translation.y));
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}

/// Screen-bound clamping of gaze positions.
extension GazePointerValidationExtension on BuildContext {
  /// Clamps the top-left [offset] of a pointer of [size] px so that the whole pointer stays on screen; returns [offset] when there is no `MediaQuery`.
  Offset validateGazePointer({required Offset offset, required double size}) {
    final media = MediaQuery.maybeOf(this);
    if (media == null) return offset;
    // Clamp ensures that the value is not smaller than 0 and not larger than (screen width - pointer size).
    final clampedX = offset.dx.clamp(0.0, media.size.width - size);
    final clampedY = offset.dy.clamp(0.0, media.size.height - size);
    return Offset(clampedX, clampedY);
  }

  /// Clamps the gaze [point] to the screen bounds (not to the drawn pointer's bounds, see [validateGazePointer]), so that a gaze at or
  /// beyond an edge or corner still hit-tests the elements that touch it.
  ///
  /// The max is slightly inside the screen: `Rect.contains` is exclusive on the right/bottom edge, so a point at exactly the screen
  /// width/height would miss an element that ends flush with the screen.
  Offset clampGazePointToScreen(Offset point) {
    final media = MediaQuery.maybeOf(this);
    if (media == null) return point;
    final maxX = max<double>(0, media.size.width - _screenEdgeInset);
    final maxY = max<double>(0, media.size.height - _screenEdgeInset);
    return Offset(point.dx.clamp(0.0, maxX), point.dy.clamp(0.0, maxY));
  }
}

/// Logical pixels the screen-clamped gaze point stays inside the right/bottom screen edge.
const double _screenEdgeInset = 0.5;

/// Dark content color used when [GazeTheme.onSurface] itself is dark.
const Color _darkContent = Color(0xFF111111);

/// Helpers for [Color].
extension ColorExtension on Color {
  /// The RGB hex string without alpha and without a leading `#`, e.g. `FFBF6E`.
  String get hex {
    final hexString = toARGB32().toRadixString(16);
    return hexString.substring(2, hexString.length);
  }

  /// This color painted over [background].
  Color blendWith({required Color background}) => Color.alphaBlend(this, background);

  /// The readable content color (label and icon) on this color, a dark one on a light and a light one on a dark background.
  ///
  /// A translucent color is painted over [backgroundColor] first (default: the theme surface), so the content is chosen for what the user actually
  /// sees. Of a dark and a light candidate (taken from [GazeTheme.onSurface] when it fits, else near black / white) the one with the higher WCAG
  /// contrast ratio wins; it depends on the color only, never on a special color of the theme.
  Color onColor({required GazeTheme theme, Color? backgroundColor}) {
    final seen = blendWith(background: backgroundColor ?? theme.surface);
    final surfaceContent = theme.onSurface;
    final surfaceContentIsLight = surfaceContent.computeLuminance() > 0.5;
    final dark = surfaceContentIsLight ? _darkContent : surfaceContent;
    final light = surfaceContentIsLight ? surfaceContent : Colors.white;
    return seen.contrastRatioTo(dark) >= seen.contrastRatioTo(light) ? dark : light;
  }

  /// The WCAG contrast ratio (1 to 21) between this color and [other], both treated as opaque.
  double contrastRatioTo(Color other) {
    final a = computeLuminance();
    final b = other.computeLuminance();
    return (max(a, b) + 0.05) / (min(a, b) + 0.05);
  }

  /// This color at 50 % opacity (used for backgrounds).
  Color get background => withValues(alpha: 0.5);

  /// This color at 40 % opacity (used for disabled elements).
  Color get disabled => withValues(alpha: 0.4);
}

/// Helpers for [String].
extension StringExtension on String {
  /// Parses this RGB hex string (6 digits, optional leading `#`) or ARGB hex string (8 digits) as a [Color]; throws for other input.
  Color get color {
    final hexString = this;
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}

/// Helpers for [Iterable].
extension IterableExt<T> on Iterable<T> {
  /// The elements with [separator] inserted between every two neighbours (like `join`, but for any type).
  Iterable<T> superJoin(T separator) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return [];
    final _l = [iterator.current];
    while (iterator.moveNext()) {
      _l
        ..add(separator)
        ..add(iterator.current);
    }
    return _l;
  }
}

/// Indexed mapping for [Iterable].
extension IndexedIterable<E> on Iterable<E> {
  /// Like `map`, but [f] also receives the index of the element.
  Iterable<T> mapIndexed<T>(T Function(E e, int i) f) {
    var i = 0;
    return map((e) => f(e, i++));
  }
}
