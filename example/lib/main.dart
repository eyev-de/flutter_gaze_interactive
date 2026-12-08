//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'tracker/combined_gaze_source.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final state = GazeInteractiveState(settingsStore: SharedPreferencesGazeSettingsStore(prefs));
  // Optional Skyle eye tracker (EAP / USB on Android, gRPC elsewhere): without a tracker nothing happens and mouse / touch keep working.
  final tracker = CombinedGazeSource.forPlatform(state.onGaze)..start();
  runApp(
    GazeContext(
      state: state,
      child: MyApp(tracker: tracker),
    ),
  );
}
