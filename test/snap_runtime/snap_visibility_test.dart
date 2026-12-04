//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _route = 'a';
const _a = Rect.fromLTWH(50, 50, 200, 100);

Widget _button(VoidCallback onTap, {Rect rect = _a}) => Positioned.fromRect(
  rect: rect,
  child: GazeButton(
    onTap: onTap,
    properties: GazeButtonProperties(route: _route, text: const Text('x'), animationDuration: 400, innerPadding: EdgeInsets.zero),
  ),
);

class _Run {
  _Run(this.tester, this.state);
  final WidgetTester tester;
  final GazeInteractiveState state;
  int now = 1000;

  Future<void> look(Offset gaze, int ms) async {
    for (var elapsed = 0; elapsed < ms; elapsed += 20) {
      now += 20;
      state.onGaze(gaze);
      await tester.pump(const Duration(milliseconds: 20));
    }
  }
}

Future<_Run> _mount(WidgetTester tester, Widget home) async {
  SharedPreferences.setMockInitialValues({});
  final state = GazeInteractiveState(settingsStore: SharedPreferencesGazeSettingsStore(await SharedPreferences.getInstance()));
  final run = _Run(tester, state);
  state.diagnosticNowMs = () => run.now;
  await tester.pumpWidget(
    GazeContext(
      state: state,
      child: MaterialApp(home: home),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
  state.currentRoute = _route;
  await tester.pump(const Duration(milliseconds: 1));
  state.dwellForGroup(GazeDwellGroup.standard);
  state.ref.read(state.recoverTime);
  state.ref.read(state.reselectionAcceleration);
  await tester.pump(const Duration(milliseconds: 1));
  return run;
}

void main() {
  testWidgets('control: a visible button is snapped and fires', (tester) async {
    var taps = 0;
    final run = await _mount(
      tester,
      Scaffold(
        body: Stack(fit: StackFit.expand, children: [_button(() => taps++), GazePointerView()]),
      ),
    );
    await run.look(_a.center, 1000);
    expect(taps, 1);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a button in an Offstage subtree is never snapped (stale cached bounds)', (tester) async {
    var taps = 0;
    var offstage = false;
    late StateSetter setOffstage;
    final run = await _mount(
      tester,
      Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            setOffstage = setState;
            return Stack(
              fit: StackFit.expand,
              children: [
                Offstage(
                  offstage: offstage,
                  child: Stack(children: [_button(() => taps++)]),
                ),
                GazePointerView(),
              ],
            );
          },
        ),
      ),
    );
    // Painted once while visible: the bounds are cached. Then the page goes offstage and keeps them.
    await run.look(const Offset(700, 500), 100);
    setOffstage(() => offstage = true);
    await tester.pump();
    await run.look(_a.center, 1500);
    expect(taps, 0);
    expect(run.state.snapView.value.targetRect, isNull);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a button in a hidden IndexedStack child is never snapped', (tester) async {
    var taps = 0;
    var index = 0;
    late StateSetter setIndex;
    final run = await _mount(
      tester,
      Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            setIndex = setState;
            return Stack(
              fit: StackFit.expand,
              children: [
                IndexedStack(
                  index: index,
                  children: [
                    Stack(children: [_button(() => taps++)]),
                    const SizedBox.expand(),
                  ],
                ),
                GazePointerView(),
              ],
            );
          },
        ),
      ),
    );
    await run.look(const Offset(700, 500), 100);
    setIndex(() => index = 1);
    await tester.pump();
    await run.look(_a.center, 1500);
    expect(taps, 0);
    expect(run.state.snapView.value.targetRect, isNull);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a button on a route below an opaque route is never snapped', (tester) async {
    var taps = 0;
    late BuildContext pageContext;
    final run = await _mount(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) {
            pageContext = context;
            return Stack(fit: StackFit.expand, children: [_button(() => taps++), GazePointerView()]);
          },
        ),
      ),
    );
    await run.look(const Offset(700, 500), 100);
    Navigator.of(pageContext).push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: SizedBox.expand())));
    await tester.pumpAndSettle();
    await run.look(_a.center, 1500);
    expect(taps, 0);
    expect(run.state.snapView.value.targetRect, isNull);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a pointer sprite drawn on top of the button does not block it (no hit test)', (tester) async {
    var taps = 0;
    final run = await _mount(
      tester,
      Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            _button(() => taps++),
            Positioned.fromRect(
              rect: Rect.fromCenter(center: _a.center, width: 50, height: 50),
              child: const ColoredBox(color: Colors.yellow),
            ),
            GazePointerView(),
          ],
        ),
      ),
    );
    await run.look(_a.center, 1000);
    expect(taps, 1);
    await tester.pump(const Duration(seconds: 2));
  });
}
