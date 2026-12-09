//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/keyboard/layouts/gaze_keyboard_layouts.dart';
import 'package:gaze_interactive/src/keyboard/layouts/gaze_keyboard_row_span.dart';

/// `keyboard_layout_labels.txt` was dumped from the layouts of the untyped key content (`Object` / `List<dynamic>`) before APPS-245: one line per
/// layout row, every key as `<type> x<widthRatio> [accent] [stacked] <content>`. Variants read `V[normal|shift|signs|signs shift]` (a key without
/// a signs layer lists two), a single label `T(text)`, an icon `#<code point>`, a spacer `_`. The test dumps the typed layouts the same way.
String _label(GazeKeyLabel label) => switch (label) {
  GazeKeyText(:final text) => text,
  GazeKeyIcon(:final icon) => '#${icon.codePoint.toRadixString(16)}',
};

String _key(Widget widget) {
  if (widget is GazeKeyboardRowSpan) return 'SPAN{${widget.rows.map((row) => row.map(_key).join(' ; ')).join(' // ')}} + ${_key(widget.trailing)}';
  if (widget is! GazeKey) return '_';
  final content = widget.content;
  final String shown;
  switch (content) {
    case GazeKeyVariants():
      final labels = [
        content.normal,
        content.shift,
        if (content.signs != content.normal || content.signsShift != content.shift) ...[content.signs, content.signsShift],
      ];
      shown = 'V[${labels.map(_label).join('|')}]';
    case GazeKeyLabel():
      shown = 'T(${_label(content)})';
  }
  return '${widget.type.name} x${widget.widthRatio} ${widget.accent ? 'accent ' : ''}${content.stacked ? 'stacked ' : ''}$shown';
}

String _dump() {
  final out = StringBuffer();
  for (final platform in [TargetPlatform.android, TargetPlatform.macOS, TargetPlatform.windows]) {
    debugDefaultTargetPlatformOverride = platform;
    for (final language in GazeKeyboardLanguage.values) {
      for (final platformType in [GazeKeyboardPlatformType.mobile, GazeKeyboardPlatformType.desktop]) {
        for (final type in GazeKeyboardType.values) {
          final state = GazeKeyboardState(
            controller: TextEditingController(),
            route: 'test',
            type: type,
            language: language,
            selectedKeyboardPlatformType: platformType,
          );
          out.writeln('== ${platform.name} ${language.name} ${platformType.name} ${type.name}');
          for (final row in GazeKeyboardLayouts.get(language, state)) {
            out.writeln(row.map(_key).join(' ; '));
          }
        }
      }
    }
  }
  debugDefaultTargetPlatformOverride = null;
  return out.toString();
}

void main() {
  test('the English and German layouts keep the content, order, width, accent and stacked flag of every key', () {
    final expected = File('test/keyboard/data/keyboard_layout_labels.txt').readAsLinesSync();
    final actual = _dump().trimRight().split('\n');
    expect(actual.length, expected.length);
    for (var i = 0; i < expected.length; i++) {
      expect(actual[i], expected[i], reason: 'line ${i + 1}');
    }
  });
}
