//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Host extends StatefulWidget {
  const _Host({super.key, required this.state, required this.controller});

  final GazeInteractiveState state;
  final ScrollController controller;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  void rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return GazeContext(
      state: widget.state,
      child: MaterialApp(
        home: SizedBox(
          width: 300,
          height: 300,
          child: GazeScrollable(
            route: 'a',
            controller: widget.controller,
            child: ListView.builder(
              controller: widget.controller,
              itemCount: 100,
              itemBuilder: (_, i) => SizedBox(height: 50, child: Text('item $i')),
            ),
          ),
        ),
      ),
    );
  }
}

Future<GazeInteractiveState> _state() async {
  SharedPreferences.setMockInitialValues({});
  return GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(await SharedPreferences.getInstance()));
}

/// Pumps the frame of a flag change and the semantics refresh that follows it.
Future<void> _settleSemantics(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

/// Whether any node of the semantics tree is a scroll area with implicit scrolling (what iOS turns into one big UIScrollView element).
bool _hasImplicitScrolling(WidgetTester tester) {
  var found = false;
  bool visit(SemanticsNode node) {
    // ignore: deprecated_member_use
    if (node.getSemanticsData().hasFlag(SemanticsFlag.hasImplicitScrolling)) found = true;
    node.visitChildren(visit);
    return true;
  }

  visit(tester.binding.pipelineOwner.semanticsOwner!.rootSemanticsNode!);
  return found;
}

void main() {
  group('GazeInteractiveState.scrollSemantics', () {
    test('defaults to true and notifies', () async {
      final state = await _state();
      expect(state.scrollSemantics, isTrue);
      final values = <bool>[];
      state.scrollSemanticsListenable.addListener(() => values.add(state.scrollSemantics));
      state.scrollSemantics = false;
      state.scrollSemantics = false;
      state.scrollSemantics = true;
      expect(values, [false, true]);
    });
  });

  group('GazeScrollable scroll semantics', () {
    testWidgets('implicit scrolling is kept while scrollSemantics is true', (tester) async {
      final handle = tester.ensureSemantics();
      final state = await _state();
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_Host(state: state, controller: controller));
      await tester.pump();
      expect(_hasImplicitScrolling(tester), isTrue);
      handle.dispose();
    });

    testWidgets('implicit scrolling is removed while scrollSemantics is false', (tester) async {
      final handle = tester.ensureSemantics();
      final state = await _state();
      final controller = ScrollController();
      addTearDown(controller.dispose);
      state.scrollSemantics = false;
      await tester.pumpWidget(_Host(state: state, controller: controller));
      await tester.pump();
      expect(_hasImplicitScrolling(tester), isFalse);
      state.scrollSemantics = true;
      await _settleSemantics(tester);
      expect(_hasImplicitScrolling(tester), isTrue);
      handle.dispose();
    });

    testWidgets('toggling the flag keeps the scroll offset', (tester) async {
      final handle = tester.ensureSemantics();
      final state = await _state();
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_Host(state: state, controller: controller));
      await tester.pump();
      controller.jumpTo(420);
      await tester.pump();
      state.scrollSemantics = false;
      await _settleSemantics(tester);
      expect(controller.offset, 420);
      expect(_hasImplicitScrolling(tester), isFalse);
      state.scrollSemantics = true;
      await _settleSemantics(tester);
      expect(controller.offset, 420);
      expect(_hasImplicitScrolling(tester), isTrue);
      handle.dispose();
    });

    testWidgets('a rebuild with the flag false does not recreate the scroll position', (tester) async {
      final state = await _state();
      final controller = ScrollController();
      addTearDown(controller.dispose);
      state.scrollSemantics = false;
      final key = GlobalKey<_HostState>();
      await tester.pumpWidget(_Host(key: key, state: state, controller: controller));
      await tester.pump();
      controller.jumpTo(300);
      final before = controller.position;
      for (var i = 0; i < 3; i++) {
        key.currentState!.rebuild();
        await tester.pump();
      }
      expect(identical(controller.position, before), isTrue);
      expect(controller.offset, 300);
    });
  });
}
