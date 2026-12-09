//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Hide the status bar / taskbar on Android so nothing covers the gaze UI.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final prefs = await SharedPreferences.getInstance();
  final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(prefs));
  runApp(GazeContext(state: state, child: const MyApp()));
}
