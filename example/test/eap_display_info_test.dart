//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:example/tracker/combined_gaze_source.dart';
import 'package:example/tracker/eap_gaze_source.dart';
import 'package:example/tracker/skyle_gaze_source.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('display info: logical resolution from physical pixels / density, mm from the dpi', () {
    final info = EapGazeSource.displayInfoFromMetrics(widthPixels: 2560, heightPixels: 1600, density: 2, xdpi: 254, ydpi: 254)!;
    expect(info.resolution.width, 1280);
    expect(info.resolution.height, 800);
    expect(info.sizeMm.width, closeTo(256, 0.001));
    expect(info.sizeMm.height, closeTo(160, 0.001));
  });

  test('display info: unusable metrics give null', () {
    expect(EapGazeSource.displayInfoFromMetrics(widthPixels: 0, heightPixels: 1600, density: 2, xdpi: 254, ydpi: 254), isNull);
    expect(EapGazeSource.displayInfoFromMetrics(widthPixels: 2560, heightPixels: 1600, density: 2, xdpi: 0, ydpi: 254), isNull);
  });

  test('platform selection: EAP on Android, gRPC elsewhere', () {
    final android = CombinedGazeSource.forPlatform((_) {}, platform: TargetPlatform.android);
    expect(android.sources.single, isA<EapGazeSource>());
    final ios = CombinedGazeSource.forPlatform((_) {}, platform: TargetPlatform.iOS);
    expect(ios.sources.single, isA<SkyleGazeSource>());
  });
}
