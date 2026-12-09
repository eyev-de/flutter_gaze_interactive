//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/core/gaze_element_data.dart';
import 'package:gaze_interactive/src/registry/gaze_element_registry.dart';

GazeElementData _element({String? route, GlobalKey? key, Rect? bounds}) => GazeElementData(key: key ?? GlobalKey(), route: route)..cachedBounds = bounds;

void main() {
  group('register / unregister', () {
    test('keeps the registration order and ignores a second registration with the same key', () {
      final registry = GazeElementRegistry();
      final key = GlobalKey();
      final first = _element(key: key);
      final other = _element();
      registry
        ..register(first)
        ..register(other)
        ..register(_element(key: key));
      expect(registry.elements, [first, other]);
      expect(registry.length, 2);
      expect(registry.contains(first), isTrue);
    });

    test('unregister removes only the element of that key', () {
      final registry = GazeElementRegistry();
      final keep = _element();
      final drop = _element();
      registry
        ..register(keep)
        ..register(drop)
        ..unregister(drop.key);
      expect(registry.elements, [keep]);
      expect(registry.contains(drop), isFalse);
    });

    test('elements is a read-only view', () {
      final registry = GazeElementRegistry();
      expect(() => registry.elements.add(_element()), throwsUnsupportedError);
    });
  });

  group('bounds', () {
    test('invalidateBounds drops every cached bounds', () {
      final registry = GazeElementRegistry();
      final a = _element(bounds: const Rect.fromLTWH(0, 0, 10, 10));
      final b = _element(bounds: const Rect.fromLTWH(5, 5, 10, 10));
      registry
        ..register(a)
        ..register(b)
        ..invalidateBounds();
      expect(a.cachedBounds, isNull);
      expect(b.cachedBounds, isNull);
    });

    test('refreshBounds keeps the bounds of an element that cannot be measured', () {
      final registry = GazeElementRegistry();
      const stale = Rect.fromLTWH(0, 0, 10, 10);
      final unmounted = _element(route: 'a', bounds: stale);
      registry
        ..register(unmounted)
        ..refreshBounds(include: (_) => true);
      expect(unmounted.cachedBounds, stale);
    });

    testWidgets('refreshBounds re-measures the included elements from the render tree and skips the others', (tester) async {
      final measuredKey = GlobalKey();
      final skippedKey = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              Positioned(
                left: 10,
                top: 20,
                width: 30,
                height: 40,
                child: StatefulBuilder(key: measuredKey, builder: (_, _) => const SizedBox.expand()),
              ),
              Positioned(
                left: 100,
                top: 100,
                width: 30,
                height: 40,
                child: StatefulBuilder(key: skippedKey, builder: (_, _) => const SizedBox.expand()),
              ),
            ],
          ),
        ),
      );
      const stale = Rect.fromLTWH(1, 1, 1, 1);
      final measured = _element(route: 'a', key: measuredKey, bounds: stale);
      final skipped = _element(route: 'b', key: skippedKey, bounds: stale);
      GazeElementRegistry()
        ..register(measured)
        ..register(skipped)
        ..refreshBounds(include: (route) => route == 'a');
      expect(measured.cachedBounds, const Rect.fromLTWH(10, 20, 30, 40));
      expect(skipped.cachedBounds, stale);
    });
  });
}
