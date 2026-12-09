# example

Example app of `gaze_interactive` with the pages Pointer & Snap, Buttons, Keyboards and Settings.

A pure library demo: mouse and touch are the gaze input, there is no eye tracker connection. Real gaze is tested in a host app like
Skyle X, which uses this package through a local `path:` override. On Android the app hides the system bars (immersive mode).

```bash
cd example
fvm flutter run -d macos
```
