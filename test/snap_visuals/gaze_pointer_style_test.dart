//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/core/gaze_pointer_style.dart';

void main() {
  test('defaults', () {
    const style = GazePointerStyle();
    expect(style.color, Colors.pink);
    expect(style.colorArgb, isNull);
    expect(style.size, 50);
    expect(style.borderWidth, 3);
    expect(style.opacity, 0.6);
    expect(style.centerDot, isFalse);
  });

  test('center dot diameter scales with the size and is clamped', () {
    expect(const GazePointerStyle(size: 20).centerDotDiameter, 4);
    expect(const GazePointerStyle(size: 50).centerDotDiameter, closeTo(6, 1e-9));
    expect(const GazePointerStyle(size: 80).centerDotDiameter, closeTo(9.6, 1e-9));
    expect(const GazePointerStyle(size: 200).centerDotDiameter, 10);
  });

  test('round-trips through JSON', () {
    const style = GazePointerStyle(colorArgb: 0xFF00BCD4, size: 20, borderWidth: 10, opacity: 0.4, centerDot: true);
    expect(GazePointerStyle.fromJsonString(style.toJsonString()), style);
    expect(GazePointerStyle.fromJson(style.toJson()), style);
    final reset = style.copyWith(colorArgb: () => null);
    expect(reset.colorArgb, isNull);
    expect(GazePointerStyle.fromJsonString(reset.toJsonString()), reset);
  });

  test('copyWith replaces only the given fields', () {
    const style = GazePointerStyle(colorArgb: 0xFF00BCD4, size: 65, borderWidth: 5, opacity: 0.8, centerDot: true);
    expect(style.copyWith(), style);
    expect(style.copyWith(size: 20).size, 20);
    expect(style.copyWith(size: 20).borderWidth, 5);
    expect(style.copyWith(colorArgb: () => 0xFF000000).colorArgb, 0xFF000000);
    expect(style.copyWith(centerDot: false).centerDot, isFalse);
  });

  test('equality and hashCode follow the fields', () {
    const a = GazePointerStyle(colorArgb: 0xFF00BCD4, size: 35);
    const b = GazePointerStyle(colorArgb: 0xFF00BCD4, size: 35);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(a.copyWith(opacity: 0.4)));
    expect(a, isNot(a.copyWith(centerDot: true)));
  });

  test('decodes missing, invalid or corrupt values to defaults', () {
    expect(GazePointerStyle.fromJsonString(null), const GazePointerStyle());
    expect(GazePointerStyle.fromJsonString(''), const GazePointerStyle());
    expect(GazePointerStyle.fromJsonString('not json'), const GazePointerStyle());
    expect(GazePointerStyle.fromJsonString('[1, 2]'), const GazePointerStyle());
    expect(
      GazePointerStyle.fromJsonString(jsonEncode({'color': 'red', 'size': 9000, 'borderWidth': -1, 'opacity': 7, 'centerDot': 'yes'})),
      const GazePointerStyle(),
    );
    // The retired shape field of the first overlay style is ignored.
    expect(GazePointerStyle.fromJsonString(jsonEncode({'shape': 'classic', 'size': 65})).size, 65);
  });

  test('clamps a saved size of the retired XXL step to XL', () {
    expect(GazePointerStyle.fromJsonString(jsonEncode({'size': 100})).size, 80);
    expect(GazePointerStyle.fromJsonString(jsonEncode({'size': 80})).size, 80);
    expect(GazePointerStyle.fromJsonString(jsonEncode({'size': 101})).size, 50);
    expect(GazePointerStyle.fromJsonString(jsonEncode({'size': 19})).size, 50);
  });
}
