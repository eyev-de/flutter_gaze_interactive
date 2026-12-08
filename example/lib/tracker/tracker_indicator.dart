//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/example_theme.dart';

/// Small dot + label, centred in the rail, showing whether an eye tracker is connected.
class TrackerIndicator extends StatelessWidget {
  const TrackerIndicator({super.key, required this.connected});

  /// Whether any eye tracker is connected.
  final ValueListenable<bool> connected;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: connected,
      builder: (context, connected, _) => Container(
        width: double.infinity,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Icon(Icons.circle, size: 12, color: connected ? ExampleTheme.connected : ExampleTheme.textMuted),
            Flexible(
              child: Text(connected ? 'Eye tracker connected' : 'Eye tracker not connected', style: ExampleTheme.caption, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}
