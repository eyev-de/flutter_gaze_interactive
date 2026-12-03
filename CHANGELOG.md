# Changelog

All notable changes to this package are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this package adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-12-03

First tagged version. The package already contains:

- Gaze buttons with a dwell-time selection animation, including reselection acceleration for repeated selections.
- Gaze keyboard with utility buttons (copy, paste, ...) and speech-to-text.
- Gaze-controlled scrollables, text field, toggle buttons, switch, radio button and date picker.
- Pointer view (passive, active and history pointer) with fixation detection.
- Route-based hit testing with configurable hit insets and hit-test diagnostics.

### Removed

- BREAKING: The legacy timer-based snapping (jump of the pointer to an element after a timer, including the shake animation) is
  removed completely: the `GazeInteractiveState.onSnap` endpoint, `SnapActiveState` / `snapActiveStateProvider`,
  `SnapIconState` / `snapIconStateProvider`, `SnapState`, `SnapElement`, `SnappingState`, `PointerSnappingRadius` and
  `IgnorePointerState` (and `GazePointerState.ignorePointer`).
- BREAKING: The persisted snapping settings `snappingRadius`, `snappingTimerMilliseconds` and `afterSnapPauseMilliseconds` with their
  notifiers and constants.
- BREAKING: `PredicateReturnState.snap` and `GazeElementData.onSnap` (`GazeElementData.snappable` and `onActivate` are kept).
- BREAKING: The gaze predicate loses its snap pointer argument; it is now
  `(element, gazePointer, itemRoute, currentRoute)`.
- BREAKING: Dependency `flutter_shake_animated`.

### Fixed

- `flutter_test` is no longer imported from `lib/` (the unused `GazeKeyboardController` was removed).
