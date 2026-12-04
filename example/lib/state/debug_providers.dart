//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

final debugButtonRadiusProvider = NotifierProvider<SimpleNotifier<BorderRadius>, BorderRadius>(() => SimpleNotifier(BorderRadius.zero));

final debugGazePointerTypeProvider = NotifierProvider<SimpleNotifier<GazePointerType>, GazePointerType>(() => SimpleNotifier(GazePointerType.passive));
