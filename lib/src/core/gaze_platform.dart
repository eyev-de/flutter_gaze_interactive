//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';

/// Platform checks of the gaze widgets (keyboard layouts, icons). They use [defaultTargetPlatform], so they work on the web and tests can override them.
abstract final class GazePlatform {
  /// Whether the platform is iOS or Android.
  static bool get isMobile => defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android;

  /// Whether the platform is iOS or macOS (Cupertino icons).
  static bool get isApple => defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS;

  /// Whether the platform is macOS.
  static bool get isMacOS => defaultTargetPlatform == TargetPlatform.macOS;

  /// Whether the platform is Windows.
  static bool get isWindows => defaultTargetPlatform == TargetPlatform.windows;
}
