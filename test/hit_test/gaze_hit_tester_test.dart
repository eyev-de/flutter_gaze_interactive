//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/core/gaze_element_data.dart';
import 'package:gaze_interactive/src/core/gaze_element_type.enum.dart';
import 'package:gaze_interactive/src/core/gaze_clock.dart';
import 'package:gaze_interactive/src/core/gaze_ref_holder.dart';
import 'package:gaze_interactive/src/core/gaze_shape.dart';
import 'package:gaze_interactive/src/diagnostics/gaze_diagnostic_sink.dart';
import 'package:gaze_interactive/src/diagnostics/gaze_error_reporter.dart';
import 'package:gaze_interactive/src/diagnostics/gaze_reachability_tracker.dart';
import 'package:gaze_interactive/src/diagnostics/gaze_sweep_stats.dart';
import 'package:gaze_interactive/src/hit_test/gaze_hit_tester.dart';
import 'package:gaze_interactive/src/registry/gaze_element_registry.dart';
import 'package:gaze_interactive/src/routing/gaze_routing.dart';

const _box = Rect.fromLTWH(0, 0, 100, 100);

/// A pointer circle of [size] centered at [center].
GazeShape _pointer(Offset center, {double size = 20}) => GazeShape(
  rect: Rect.fromCenter(center: center, width: size, height: size),
  borderRadius: BorderRadius.circular(size / 2),
);

class _Rig {
  _Rig() {
    routing = GazeRouting(GazeRefHolder());
    final clock = GazeClock();
    final errors = GazeErrorReporter(sink, clock, stats);
    tester = GazeHitTester(registry, routing, errors, GazeReachabilityTracker(sink, clock, stats), stats);
  }

  final registry = GazeElementRegistry();
  final stats = GazeSweepStats();
  final sink = GazeDiagnosticSink();
  final diagnostics = <String>[];
  late final GazeRouting routing;
  late final GazeHitTester tester;
  final log = <String>[];

  GazeElementData add(String name, {String route = 'a', GazeElementType type = GazeElementType.all, Rect? bounds = _box, void Function()? onEnter}) {
    final element = GazeElementData(
      key: GlobalKey(),
      route: route,
      type: type,
      onGazeEnter: () {
        log.add('enter $name');
        onEnter?.call();
      },
      onGazeLeave: () => log.add('leave $name'),
    )..cachedBounds = bounds;
    registry.register(element);
    return element;
  }
}

void main() {
  late _Rig rig;

  setUp(() {
    rig = _Rig();
    rig.sink.onDiagnostic = (message, {error, stackTrace}) => rig.diagnostics.add(message);
  });

  group('looked at', () {
    test('an element on the current route that the pointer overlaps is entered once and left when the pointer moves away', () {
      rig.add('box');
      rig.tester.sweep(_pointer(const Offset(50, 50)), 'a');
      rig.tester.sweep(_pointer(const Offset(55, 50)), 'a');
      expect(rig.log, ['enter box']);
      expect(rig.tester.current, hasLength(1));
      rig.tester.sweep(_pointer(const Offset(500, 500)), 'a');
      expect(rig.log, ['enter box', 'leave box']);
      expect(rig.tester.current, isEmpty);
    });

    test('only the inner area of the pointer counts: 60% of a 70 px pointer is a radius of 21 px', () {
      rig.add('near', bounds: const Rect.fromLTWH(15, -5, 20, 10));
      rig.add('far', bounds: const Rect.fromLTWH(30, -5, 20, 10));
      rig.tester.sweep(_pointer(Offset.zero, size: 70), 'a');
      expect(rig.log, ['enter near']);
    });

    test('an element flush in the corner is looked at by a pointer centered on the corner', () {
      rig.add('corner', bounds: const Rect.fromLTWH(0, 0, 20, 20));
      rig.tester.sweep(_pointer(Offset.zero), 'a');
      expect(rig.log, ['enter corner']);
    });
  });

  group('route', () {
    test('an element of another route is not entered and counts as filtered', () {
      rig.add('other', route: 'b');
      rig.tester.sweep(_pointer(const Offset(50, 50)), 'a');
      expect(rig.log, isEmpty);
      expect(rig.stats.filtered, 1);
      expect(rig.stats.reachable, 0);
    });

    test('an element without a route belongs to every route', () {
      final element = rig.add('any');
      expect(GazeElementData(key: element.key).route, isNull);
      rig.registry.unregister(element.key);
      rig.registry.register(GazeElementData(key: GlobalKey(), onGazeEnter: () => rig.log.add('enter any'))..cachedBounds = _box);
      rig.tester.sweep(_pointer(const Offset(50, 50)), 'a');
      expect(rig.log, ['enter any']);
    });

    test('the route filter decides instead of the equal-route default and is asked per element', () {
      rig.add('home', route: 'home');
      rig.add('page');
      rig.routing.routeFilter = (itemRoute, currentRoute) => itemRoute == 'home' || itemRoute == currentRoute;
      rig.tester.sweep(_pointer(const Offset(50, 50)), 'a');
      expect(rig.log, ['enter home', 'enter page']);
      rig.routing.routeFilter = (itemRoute, currentRoute) => false;
      rig.tester.sweep(_pointer(const Offset(50, 50)), 'a');
      expect(rig.log, ['enter home', 'enter page', 'leave home', 'leave page']);
    });
  });

  group('selectables', () {
    test('are measured (reachable) but never entered', () {
      rig.add('button', type: GazeElementType.selectable);
      rig.tester.sweep(_pointer(const Offset(50, 50)), 'a');
      expect(rig.log, isEmpty);
      expect(rig.tester.current, isEmpty);
      expect(rig.stats.registered, 1);
      expect(rig.stats.reachable, 1);
    });
  });

  group('bounds', () {
    test('an element whose bounds are unknown is not entered and counts as no bounds', () {
      rig.add('unmeasured', bounds: null);
      rig.tester.sweep(_pointer(const Offset(50, 50)), 'a');
      expect(rig.log, isEmpty);
      expect(rig.stats.nullBounds, 1);
    });
  });

  group('errors', () {
    test('a throwing onGazeEnter is reported and does not stop the other elements', () {
      rig.add('broken', onEnter: () => throw StateError('boom'));
      rig.add('healthy');
      rig.tester.sweep(_pointer(const Offset(50, 50)), 'a');
      expect(rig.log, ['enter broken', 'enter healthy']);
      expect(rig.diagnostics, hasLength(1));
      expect(rig.diagnostics.single, contains('onGazeEnter'));
      expect(rig.tester.current, hasLength(2));
    });

    test('a throwing route filter marks only that element as not looked at', () {
      rig.add('broken', route: 'broken');
      rig.add('healthy');
      rig.routing.routeFilter = (itemRoute, currentRoute) {
        if (itemRoute == 'broken') throw StateError('boom');
        return itemRoute == currentRoute;
      };
      rig.tester.sweep(_pointer(const Offset(50, 50)), 'a');
      expect(rig.log, ['enter healthy']);
      expect(rig.diagnostics.single, contains('hit-test'));
      expect(rig.stats.errors, 1);
    });
  });

  group('leaveAll', () {
    test('leaves every entered element and empties the list', () {
      rig.add('one');
      rig.add('two');
      rig.tester.sweep(_pointer(const Offset(50, 50)), 'a');
      rig.log.clear();
      rig.tester.leaveAll();
      expect(rig.log, ['leave one', 'leave two']);
      expect(rig.tester.current, isEmpty);
    });
  });
}
