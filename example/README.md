# example

Example app of `gaze_interactive` with the pages Pointer & Snap, Buttons, Keyboards and Settings.

Mouse and touch work as gaze input. Optionally the app connects to a Skyle eye tracker over gRPC (`lib/tracker/skyle_gaze_source.dart`);
without a tracker nothing happens.

```bash
cd example
fvm flutter run -d macos
```
