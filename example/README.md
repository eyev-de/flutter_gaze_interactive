# example

Example app of `gaze_interactive` with the pages Pointer & Snap, Buttons, Keyboards and Settings.

Mouse and touch work as gaze input. Optionally the app takes the gaze of a Skyle eye tracker (`lib/tracker/`); without a tracker
nothing happens and mouse / touch keep working. The connection depends on the platform:

- Android: the Skyle is plugged in via USB and read over EAP by `flutter_skyle` (`eap_gaze_source.dart`). Plugging it in opens the app
  and Android asks for the USB permission. Since the USB port is taken by the tracker, run the app over wireless debugging.
- Everywhere else (macOS, iOS simulator, ...): the Skyle as a network device over gRPC with `skyle_api` (`skyle_gaze_source.dart`).
  EAP is not used on iOS: it needs an MFi protocol string and an Apple approved bundle id.

The tracker indicator below the navigation shows whether a tracker is connected. On Android the app hides the system bars.

```bash
cd example
fvm flutter run -d macos
```

Known issue: on Android a hot restart can crash the app while `flutter_skyle` is connected (APPS-238); use hot reload or a full relaunch.
