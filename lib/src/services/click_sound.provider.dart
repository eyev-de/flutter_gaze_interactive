//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../gaze_interactive_provider.dart';

part 'click_sound.provider.g.dart';

/// Plays the configured click sound; awaitable by host apps (e.g. to preview the sound in the settings). With `defaultVolume` set the default volume
/// is used instead of the configured one.
@riverpod
Future<void> gazeButtonMaybePlaySound(Ref ref, {bool defaultVolume = false}) => ref.read(gazeInteractiveProvider).playClickSound(defaultVolume: defaultVolume);
