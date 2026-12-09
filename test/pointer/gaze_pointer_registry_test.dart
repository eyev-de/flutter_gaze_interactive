//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/core/gaze_element_data.dart';
import 'package:gaze_interactive/src/pointer/gaze_pointer_registry.dart';

GazePointerData _view({bool drawsHighlight = false, bool appLevel = false, bool Function()? onActiveRoute}) => GazePointerData(key: GlobalKey(), onGaze: (_) {})
  ..drawsSnapHighlight = drawsHighlight
  ..isAppLevel = appLevel
  ..isOnActiveRoute = onActiveRoute;

void main() {
  test('register is idempotent per key and unregister removes the view', () {
    final registry = GazePointerRegistry();
    final view = _view();
    registry
      ..register(view)
      ..register(GazePointerData(key: view.key, onGaze: (_) {}));
    expect(registry.current, view);
    registry.unregister(view.key);
    expect(registry.isEmpty, isTrue);
    expect(registry.current, isNull);
  });

  test('the current view is the latest one on an active route; a popped route is skipped at once', () {
    final registry = GazePointerRegistry();
    var topActive = true;
    final bottom = _view();
    final top = _view(onActiveRoute: () => topActive);
    registry
      ..register(bottom)
      ..register(top);
    expect(registry.current, top);
    topActive = false;
    expect(registry.current, bottom);
  });

  test('when no view is on an active route the latest one stays current', () {
    final registry = GazePointerRegistry();
    final only = _view(onActiveRoute: () => false);
    registry.register(only);
    expect(registry.current, only);
  });

  test('an app-level view that draws the highlight owns it, otherwise the latest drawing view on an active route', () {
    final registry = GazePointerRegistry();
    final appLevel = _view(drawsHighlight: true, appLevel: true);
    final page = _view(drawsHighlight: true);
    final silent = _view();
    registry
      ..register(appLevel)
      ..register(page)
      ..register(silent);
    expect(registry.isSnapHighlightOwner(appLevel.key), isTrue);
    expect(registry.isSnapHighlightOwner(page.key), isFalse);
    expect(registry.isSnapHighlightOwner(silent.key), isFalse);
    registry.unregister(appLevel.key);
    expect(registry.isSnapHighlightOwner(page.key), isTrue);
  });

  test('the current pointer is custom when it neither draws the highlight nor sits above the app', () {
    final registry = GazePointerRegistry();
    expect(registry.currentIsCustom, isFalse);
    final library = _view(drawsHighlight: true);
    final custom = _view();
    registry.register(library);
    expect(registry.currentIsCustom, isFalse);
    registry.register(custom);
    expect(registry.currentIsCustom, isTrue);
  });

  group('pointer state', () {
    test('there is no gaze until one is marked', () {
      final registry = GazePointerRegistry();
      expect(registry.hasGaze, isFalse);
      registry.markGaze();
      expect(registry.hasGaze, isTrue);
    });

    testWidgets('report marks the gaze and publishes the pointer rect', (tester) async {
      final registry = GazePointerRegistry();
      late WidgetRef widgetRef;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              widgetRef = ref;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(widgetRef.read(registry.rectProvider), Rect.zero);
      registry.report(widgetRef, const Offset(100, 50), const Size(20, 10));
      expect(registry.hasGaze, isTrue);
      expect(widgetRef.read(registry.rectProvider), const Rect.fromLTWH(90, 45, 20, 10));
    });

    test('the passive pointer builder is unset by default', () {
      expect(GazePointerRegistry().passivePointerBuilder, isNull);
    });
  });
}
