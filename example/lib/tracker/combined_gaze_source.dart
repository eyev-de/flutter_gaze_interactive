//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'eap_gaze_source.dart';
import 'gaze_source.dart';
import 'skyle_gaze_source.dart';

/// All eye tracker inputs that make sense on this platform, behind one [connected] flag for the indicator.
///
/// - Android: Skyle over EAP / USB ([EapGazeSource]) only; gRPC cannot reach the tracker there.
/// - Everywhere else: Skyle over gRPC ([SkyleGazeSource]), i.e. the tracker as a network device (Mac, iOS simulator).
///
/// EAP is not enabled on iOS: it needs the ExternalAccessory framework with an MFi protocol string in Info.plist and a bundle id Apple
/// approved for the accessory, which this example does not have.
class CombinedGazeSource implements GazeSource {
  CombinedGazeSource(this.sources) {
    for (final source in sources) {
      source.connected.addListener(_update);
    }
  }

  /// The sources for [platform] (defaults to the running one), all feeding [onGaze].
  factory CombinedGazeSource.forPlatform(void Function(Offset position) onGaze, {TargetPlatform? platform}) {
    return CombinedGazeSource([
      if ((platform ?? defaultTargetPlatform) == TargetPlatform.android) EapGazeSource(onGaze: onGaze) else SkyleGazeSource(onGaze: onGaze),
    ]);
  }

  final List<GazeSource> sources;
  final ValueNotifier<bool> _connected = ValueNotifier(false);

  /// True while at least one source is connected.
  @override
  ValueListenable<bool> get connected => _connected;

  @override
  void start() {
    for (final source in sources) {
      source.start();
    }
  }

  void _update() => _connected.value = sources.any((source) => source.connected.value);

  @override
  Future<void> dispose() async {
    for (final source in sources) {
      source.connected.removeListener(_update);
    }
    await Future.wait(sources.map((source) => source.dispose()));
    _connected.dispose();
  }
}
