//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/widgets/pointer/view/pointer_view.provider.dart';
import 'package:gaze_interactive/src/widgets/pointer/view/pointer_visibility.provider.dart';

/// Counts the listeners that are currently attached to the history limit.
class _CountingHistoryNumber extends GazePointerHistoryNumber {
  int listeners = 0;

  @override
  int build() {
    ref
      ..onAddListener(() => listeners++)
      ..onRemoveListener(() => listeners--);
    return 3;
  }
}

void main() {
  // APPS-274: every gaze sample used to add a subscription to the history limit,
  // so each later sample walked a longer list until the app froze.
  test('pointer updates do not pile up subscriptions on the history limit', () {
    final counting = _CountingHistoryNumber();
    final container = ProviderContainer(overrides: [gazePointerHistoryNumberProvider.overrideWith(() => counting)]);
    addTearDown(container.dispose);
    container
      ..listen(pointerOffsetProvider, (_, _) {})
      ..listen(pointerHistoryProvider, (_, _) {});

    final pointer = container.read(pointerOffsetProvider.notifier);
    for (var i = 0; i < 500; i++) {
      pointer.update(offset: Offset(i.toDouble(), 0));
    }

    expect(counting.listeners, lessThanOrEqualTo(1));
    expect(container.read(pointerHistoryProvider).length, 3);
  });
}
