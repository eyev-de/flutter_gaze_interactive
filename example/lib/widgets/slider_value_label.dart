//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/widgets.dart';
import 'package:gaze_interactive/api.dart';

/// The step content of every slider of the example: the value of the step as plain text.
Widget sliderValueLabel(BuildContext context, GazeSliderStep step) => Text('${step.value}');
