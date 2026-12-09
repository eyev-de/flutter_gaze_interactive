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
import 'package:gaze_interactive/src/keyboard/text/text_editing_controller_notifier.dart';

GazeKeyboardState _state(TextEditingController controller) =>
    GazeKeyboardState(controller: controller, route: 'test', selectedKeyboardPlatformType: GazeKeyboardPlatformType.desktop);

/// Pumps a row with the buttons that are enabled by the text: two copy buttons, cut, delete, delete word, delete all, select and the cursor buttons.
Future<ProviderContainer> _pump(WidgetTester tester, GazeKeyboardState state, {List<ProviderObserver> observers = const []}) async {
  final node = FocusNode();
  addTearDown(node.dispose);
  final buttons = <Widget>[
    GazeKeyboardCopyButton(state: state, node: node),
    GazeKeyboardCopyButton(state: state, node: node),
    GazeKeyboardCutButton(state: state, node: node),
    GazeKeyboardDeleteButton(state: state, node: node),
    GazeKeyboardDeleteWordButton(state: state, node: node),
    GazeKeyboardDeleteAllButton(state: state, node: node),
    GazeKeyboardSelectButton(state: state, node: node),
    GazeKeyboardMoveCursorLeftButton(state: state, node: node),
    GazeKeyboardMoveCursorRightButton(state: state, node: node),
  ];
  await tester.pumpWidget(
    ProviderScope(
      observers: observers,
      overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: GazeInMemorySettingsStore()))],
      child: MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 1800,
            height: 100,
            child: Row(children: [for (final button in buttons) Expanded(child: button)]),
          ),
        ),
      ),
    ),
  );
  return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
}

/// The state of the buttons: true while the button reacts to a press.
List<bool> _enabled(WidgetTester tester) => [
  for (final element in find.byType(GazeButton).evaluate()) (element.widget as GazeButton).properties.gazeInteractive,
];

void main() {
  test('the keyboard state has one controller text provider', () {
    final state = _state(TextEditingController());
    expect(identical(state.controllerTextProvider, state.controllerTextProvider), isTrue);
    expect(identical(_state(TextEditingController()).controllerTextProvider, state.controllerTextProvider), isFalse);
  });

  testWidgets('all buttons of a keyboard share one controller text provider', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final state = _state(controller);
    final observer = _AddedProviders();
    await _pump(tester, state, observers: [observer]);
    final textProviders = observer.added.where((provider) => provider is NotifierProvider<TextEditingControllerTextNotifier, String>);
    expect(textProviders, [state.controllerTextProvider]);
  });

  testWidgets('a text change enables and disables the text buttons together', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await _pump(tester, _state(controller));
    expect(_enabled(tester), everyElement(isFalse), reason: 'no text');

    controller.text = 'hello';
    await tester.pump();
    expect(_enabled(tester), everyElement(isTrue), reason: 'text');

    controller.text = '';
    await tester.pump();
    expect(_enabled(tester), everyElement(isFalse), reason: 'text cleared');
  });

  testWidgets('only delete all stays enabled while the keyboard is disabled', (tester) async {
    final controller = TextEditingController(text: 'hello');
    addTearDown(controller.dispose);
    final state = _state(controller);
    final container = await _pump(tester, state);
    container.read(state.disableStateProvider.notifier).set(true);
    await tester.pump();
    final deleteAll = find.descendant(of: find.byType(GazeKeyboardDeleteAllButton), matching: find.byType(GazeButton));
    expect(tester.widget<GazeButton>(deleteAll).properties.gazeInteractive, isTrue);
    expect(_enabled(tester).where((enabled) => enabled), hasLength(1));
  });

  testWidgets('the select mode ends when the text is cleared', (tester) async {
    final controller = TextEditingController(text: 'hello');
    addTearDown(controller.dispose);
    final state = _state(controller);
    final container = await _pump(tester, state);
    container.read(state.selectingStateProvider.notifier).set(true);
    await tester.pump();
    controller.text = '';
    await tester.pump();
    expect(container.read(state.selectingStateProvider), isFalse);
  });
}

/// Records the providers that were created in the scope.
final class _AddedProviders extends ProviderObserver {
  final added = <Object>[];

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) => added.add(context.provider);
}
