//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/widgets/snap/gaze_snap_highlight.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _route = '/games/dialog';
const _a = Rect.fromLTWH(50, 50, 200, 100);

/// Mirrors Skyle's `Routes.gazeInteractionRouteFilter`.
bool _filter(String? itemRoute, String currentRoute) {
  if (itemRoute == null) return true;
  if (currentRoute.endsWith('dialog')) return itemRoute == currentRoute;
  return itemRoute == currentRoute || itemRoute == '/home';
}

/// A page with its own pointer like the Skyle games (Snake, Space Invaders, game slider, wheelchair): registers its own [GazePointerData] (in the
/// State constructor, like they do), draws a filled circle on top of everything and, unless [feedsSnap] is off, feeds `onPointerMove` itself.
class _CustomPointer extends StatefulWidget {
  const _CustomPointer({required this.state, this.feedsSnap = true});

  final GazeInteractiveState state;
  final bool feedsSnap;

  @override
  State<_CustomPointer> createState() => _CustomPointerState();
}

class _CustomPointerState extends State<_CustomPointer> {
  _CustomPointerState();

  final _key = GlobalKey();
  Offset _at = Offset.zero;

  @override
  void initState() {
    super.initState();
    widget.state.register(GazePointerData(key: _key, onGaze: _onGaze));
  }

  void _onGaze(Offset gaze) {
    setState(() => _at = gaze);
    if (widget.feedsSnap) widget.state.onPointerMove(gaze, const Size(50, 50));
  }

  @override
  void dispose() {
    widget.state.unregister(key: _key, type: GazeElementType.pointer);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: _at.dx - 25,
          top: _at.dy - 25,
          width: 50,
          height: 50,
          // The game sprite sits on top of the element under the gaze by design.
          child: DecoratedBox(
            decoration: BoxDecoration(color: Colors.yellow, shape: BoxShape.circle),
          ),
        ),
      ],
    );
  }
}

class _Run {
  _Run(this.tester, this.state, this.taps);
  final WidgetTester tester;
  final GazeInteractiveState state;
  final ValueNotifier<int> taps;
  int now = 1000;

  Future<void> look(Offset gaze, int ms) async {
    for (var elapsed = 0; elapsed < ms; elapsed += 20) {
      now += 20;
      state.onGaze(gaze);
      await tester.pump(const Duration(milliseconds: 20));
    }
  }
}

/// A dialog-route button, the main pointer view (with [mainState]) and a custom pointer page registered after it.
Future<_Run> _mount(
  WidgetTester tester, {
  GazePointerState? mainState,
  bool customPointer = true,
  bool customFeedsSnap = true,
  int extraViews = 0,
  GazePointerStyle? style,
}) async {
  SharedPreferences.setMockInitialValues({});
  final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(await SharedPreferences.getInstance()));
  final taps = ValueNotifier(0);
  final run = _Run(tester, state, taps);
  state.diagnosticNowMs = () => run.now;
  state.routeFilter = _filter;
  if (style != null) await state.editSettings((s) => s.copyWith(pointerStyle: style), persist: false);
  await tester.pumpWidget(
    GazeContext(
      state: state,
      child: MaterialApp(
        home: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fromRect(
                rect: _a,
                child: GazeButton(
                  onTap: () => taps.value++,
                  properties: GazeButtonProperties(route: _route, text: const Text('Play again'), animationDuration: 600, innerPadding: EdgeInsets.zero),
                ),
              ),
              GazePointerView(state: mainState),
              if (customPointer) _CustomPointer(state: state, feedsSnap: customFeedsSnap),
              for (var i = 0; i < extraViews; i++) GazePointerView(key: ValueKey('extra$i')),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
  state.currentRoute = _route;
  await tester.pump(const Duration(milliseconds: 1));
  state.ref.read(state.recoverTime);
  state.ref.read(state.reselectionAcceleration);
  await tester.pump(const Duration(milliseconds: 1));
  return run;
}

void main() {
  testWidgets('a button is activated by gaze while a page registered its own pointer (Snake pattern)', (tester) async {
    final run = await _mount(tester);
    await run.look(_a.center, 1000);
    expect(run.taps.value, 1);
    expect(run.state.snap.view.value.fireTick, 1);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a custom pointer that never calls onPointerMove does not leave the buttons dead (the raw gaze feeds the snap)', (tester) async {
    final run = await _mount(tester, customFeedsSnap: false);
    await run.look(_a.center, 1000);
    expect(run.taps.value, 1);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('the snap box is drawn by the main pointer view while a custom pointer is the current one', (tester) async {
    final run = await _mount(tester);
    await run.look(_a.center, 200);
    expect(run.state.snap.view.value.targetRect, isNotNull);
    expect(find.byType(GazeSnapHighlight), findsOneWidget);
    expect(tester.widget<GazeSnapHighlight>(find.byType(GazeSnapHighlight)).targetRect, isNotNull);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('an absolute opacity dims the free ring only, a snapped box keeps the full style opacity', (tester) async {
    const style = GazePointerStyle(opacity: 0.9);
    final run = await _mount(tester, mainState: GazePointerState(absoluteOpacityValue: 0.2), customPointer: false, style: style);
    await run.look(const Offset(600, 400), 100);
    expect(tester.widget<GazeSnapHighlight>(find.byType(GazeSnapHighlight)).style.opacity, 0.2);
    await run.look(_a.center, 200);
    final snapped = tester.widget<GazeSnapHighlight>(find.byType(GazeSnapHighlight));
    expect(snapped.targetRect, isNotNull);
    expect(snapped.style.opacity, 0.9);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('an invisible view (absolute opacity 0) draws no highlight but still activates the buttons', (tester) async {
    final run = await _mount(tester, mainState: GazePointerState(absoluteOpacityValue: 0), customPointer: false);
    await run.look(_a.center, 1000);
    expect(find.byType(GazeSnapHighlight), findsNothing);
    expect(run.taps.value, 1);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('with several library pointer views mounted only the topmost one draws the highlight', (tester) async {
    final run = await _mount(tester, extraViews: 2, customPointer: false);
    await run.look(_a.center, 200);
    expect(find.byType(GazeSnapHighlight), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
