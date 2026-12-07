//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//
import 'dart:math';

import 'package:flutter/material.dart';
import '../theme/gaze_theme.dart';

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

extension GazePointerValidationExtension on BuildContext {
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

extension ColorExtension on Color {
  String get hex {
    final hexString = toARGB32().toRadixString(16);
    return hexString.substring(2, hexString.length);
  }

  Color blendWith({required Color background}) => Color.alphaBlend(this, background);

  /// A readable content color on this color (blended over [backgroundColor], default the theme surface).
  Color onColor({required GazeTheme theme, Color? backgroundColor, required bool disabled}) {
    final color = blendWith(background: backgroundColor ?? theme.surface);
    final dark = color == theme.accent ? theme.onAccent : Colors.black;
    if (disabled) return theme.disabledContent;
    return color.computeLuminance() > 0.5 ? dark : theme.onSurface;
  }

  Color get background => withValues(alpha: 0.5);

  Color get disabled => withValues(alpha: 0.4);
}

extension StringExtension on String {
  Color get color {
    final hexString = this;
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}

extension IterableExt<T> on Iterable<T> {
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

extension IndexedIterable<E> on Iterable<E> {
  Iterable<T> mapIndexed<T>(T Function(E e, int i) f) {
    var i = 0;
    return map((e) => f(e, i++));
  }
}
