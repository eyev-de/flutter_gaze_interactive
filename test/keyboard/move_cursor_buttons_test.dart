//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/keyboard/gaze_keyboard_state.dart';
import 'package:gaze_interactive/src/keyboard/utility_buttons/gaze_keyboard_move_cursor_down_button.dart';
import 'package:gaze_interactive/src/keyboard/utility_buttons/gaze_keyboard_move_cursor_up_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _text = 'hello world';
const _caret = TextSelection.collapsed(offset: 5);

/// Pumps the cursor button built by [button] and taps it; returns the controller of the keyboard state.
Future<TextEditingController> _tapButton(
  WidgetTester tester,
  Widget Function(GazeKeyboardState state, FocusNode node) button, {
  required void Function(GazeKeyboardState state) configure,
}) async {
  SharedPreferences.setMockInitialValues({});
  final gaze = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(await SharedPreferences.getInstance()));
  final controller = TextEditingController(text: _text)..selection = _caret;
  final node = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(node.dispose);
  final state = GazeKeyboardState(controller: controller, route: 'test');
  configure(state);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [gazeInteractiveProvider.overrideWithValue(gaze)],
      child: MaterialApp(
        home: Scaffold(
          body: Center(child: SizedBox(width: 120, height: 80, child: button(state, node))),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
  await tester.tap(find.byType(GazeButton));
  await tester.pump();
  return controller;
}

void main() {
  group('cursor up and down buttons only call the host callback', () {
    testWidgets('up calls onMoveCursorUp and leaves the caret alone', (tester) async {
      final calls = <bool>[];
      final controller = await _tapButton(
        tester,
        (state, node) => GazeKeyboardMoveCursorUpButton(state: state, node: node),
        configure: (state) => state.onMoveCursorUp = ({bool selecting = false}) => calls.add(selecting),
      );
      expect(calls, [false]);
      expect(controller.text, _text);
      expect(controller.selection, _caret);
    });

    testWidgets('down calls onMoveCursorDown and leaves the caret alone', (tester) async {
      final calls = <bool>[];
      final controller = await _tapButton(
        tester,
        (state, node) => GazeKeyboardMoveCursorDownButton(state: state, node: node),
        configure: (state) => state.onMoveCursorDown = ({bool selecting = false}) => calls.add(selecting),
      );
      expect(calls, [false]);
      expect(controller.text, _text);
      expect(controller.selection, _caret);
    });
  });
}
