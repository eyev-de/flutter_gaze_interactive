//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'gaze_interactive_state.dart';

/// The gaze state of the app. `GazeContext` overrides it with the host's [GazeInteractiveState].
final gazeInteractiveProvider = Provider<GazeInteractiveState>((ref) => throw UnimplementedError());
