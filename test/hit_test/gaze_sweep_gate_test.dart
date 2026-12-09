//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/src/hit_test/gaze_sweep_gate.dart';

void main() {
  test('the first sample always sweeps', () {
    expect(GazeSweepGate().shouldSweep(const Offset(10, 10)), isTrue);
  });

  test('a sample that moved less than 4 px is skipped, one that moved further sweeps', () {
    final gate = GazeSweepGate()..shouldSweep(const Offset(10, 10));
    expect(gate.shouldSweep(const Offset(12, 10)), isFalse);
    expect(gate.shouldSweep(const Offset(13, 12)), isFalse, reason: 'still measured against the last sweep position');
    expect(gate.shouldSweep(const Offset(14, 10)), isTrue);
  });

  test('reset makes the next sample sweep, also at the same position', () {
    final gate = GazeSweepGate()..shouldSweep(const Offset(10, 10));
    expect(gate.shouldSweep(const Offset(10, 10)), isFalse);
    gate.reset();
    expect(gate.shouldSweep(const Offset(10, 10)), isTrue);
  });
}
