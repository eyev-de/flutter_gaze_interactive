//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

// A button that sits at _a once every transform around it has settled.
const _route = 'a';
const _a = Rect.fromLTWH(50, 50, 200, 100);

Widget _button(VoidCallback onTap) => Positioned.fromRect(
  rect: _a,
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
  final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(await SharedPreferences.getInstance()));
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

/// The page transition of the Skyle app (PageWrapper): a slide in from the right behind the route's own RepaintBoundary.
Route<void> _slideRoute(Widget child) => PageRouteBuilder<void>(
  pageBuilder: (context, animation, secondaryAnimation) => child,
  transitionsBuilder: (context, animation, secondaryAnimation, child) => SlideTransition(
    position: animation.drive(Tween(begin: const Offset(1, 0), end: Offset.zero).chain(CurveTween(curve: Curves.ease))),
    child: child,
  ),
);

class _Slide extends StatefulWidget {
  const _Slide({super.key, required this.child});
  final Widget child;

  @override
  State<_Slide> createState() => _SlideState();
}

/// Slides its (RepaintBoundary wrapped) child from far right to its place once [go] is called, without any rebuild of the child.
class _SlideState extends State<_Slide> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 300), value: 0);

  void go() => _controller.forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SlideTransition(
    position: Tween(begin: const Offset(0.5, 0), end: Offset.zero).animate(_controller),
    child: RepaintBoundary(child: widget.child),
  );
}

void main() {
  testWidgets('a button first painted while a pushed route slides in is snapped at its settled position', (tester) async {
    var taps = 0;
    final run = await _mount(tester, const SizedBox.expand());
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(
        _slideRoute(
          Scaffold(
            // Own boundaries, like the tiles of a real page: the pointer view repainting must not repaint the button.
            body: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(child: Stack(children: [_button(() => taps++)])),
                RepaintBoundary(child: GazePointerView()),
              ],
            ),
          ),
        ),
      ),
    );
    // The first frames paint the page (and the button, caching its bounds) far to the right; the rest of the slide only re-offsets the retained
    // layer. No pointer event, no repaint of the button afterwards.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(GazeButton)), _a);

    await run.look(_a.center, 1000);
    expect(taps, 1);
    expect(run.state.snapView.value.targetRect, _a);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('bounds are re-measured while the route slides, not only after it settled', (tester) async {
    final run = await _mount(tester, const SizedBox.expand());
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(
        _slideRoute(
          Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(child: Stack(children: [_button(() {})])),
                RepaintBoundary(child: GazePointerView()),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    // Mid slide: a gaze sample re-measures (throttled), so the cached rect follows the visible tile.
    await tester.pump(const Duration(milliseconds: 100));
    run.now += 200;
    run.state.onGaze(const Offset(700, 500));
    final mid = run.state.registeredElements.single.cachedBounds!;
    expect(mid, tester.getRect(find.byType(GazeButton)));
    expect(mid.left, greaterThan(_a.left));
    await tester.pumpAndSettle();
    expect(run.state.registeredElements.single.cachedBounds, _a);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a transform that settles without a route change and without repainting the button is picked up', (tester) async {
    var taps = 0;
    final slideKey = GlobalKey<_SlideState>();
    final run = await _mount(
      tester,
      Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            _Slide(
              key: slideKey,
              child: Stack(children: [_button(() => taps++)]),
            ),
            RepaintBoundary(child: GazePointerView()),
          ],
        ),
      ),
    );
    // Painted once at the offset position (cached), then it slides to _a with no repaint of the button.
    expect(run.state.registeredElements.single.cachedBounds!.left, greaterThan(_a.left));
    slideKey.currentState!.go();
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(GazeButton)), _a);

    await run.look(_a.center, 1000);
    expect(taps, 1);
    expect(run.state.snapView.value.targetRect, _a);
    await tester.pump(const Duration(seconds: 2));
  });
}
