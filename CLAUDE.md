# CLAUDE.md - gaze_interactive

## Project Overview
Flutter package (`gaze_interactive`) by eyeV GmbH that provides gaze-interactive widgets for eye-tracker and pointer device integration. Used to build accessible UIs controllable via eye gaze.

## Tech Stack
- **Flutter** pinned with FVM in `.fvmrc` (read it, do not assume a version); always `fvm flutter ...` / `fvm dart ...`
- **Dart SDK** >=3.8.0 <4.0.0, Flutter >=3.38.0 (package constraints in `pubspec.yaml`)
- **State management**: Riverpod (flutter_riverpod + riverpod_annotation)
- **Code generation**: freezed, riverpod_generator, json_serializable, build_runner
- **Other key deps**: audioplayers, speech_to_text, shared_preferences, clipboard_watcher, intl, logger

## Project Structure
```
lib/
  api.dart              # Public API barrel file (library gaze_interactive)
  src/
    gaze_interactive_state.dart     # GazeInteractiveState: thin facade composing the parts below
    gaze_interactive_provider.dart  # gazeInteractiveProvider
    gaze_context.dart   # GazeContext widget
    core/               # Core utilities, models, extensions, constants, clock, ref holder
    registry/           # GazeElementRegistry (registered elements, cached bounds), GazeBoundsRefresher
    hit_test/           # GazeHitTester (sweep for non-selectables), GazeSweepGate (movement gate)
    pointer/            # GazePointerRegistry (pointer views, highlight owner), GazeIdleTimer
    routing/            # GazeRouting (current route, active flag, route filter)
    diagnostics/        # Rate-limited element errors, reachability episodes, diagnostic sink
    services/           # GazeSpeechInput / GazeSoundPlayer interfaces + plugin adapters, click sound provider
    settings/           # GazeSettings, GazeSettingsStore (+ SharedPreferences / in-memory), controller, notifier
    theme/              # GazeTheme (ThemeExtension): the colors of the keyboard, dialogs, date picker, scroll indicators
    l10n/               # GazeStrings (English defaults) + GazeStringsScope: every user-visible text
    snap/               # Snap-to-item engine (GazeSnapEngine), in-app snap runtime, target builder, view state, resolver
    keyboard/           # Self-contained keyboard layer (GazeKeyboard.show, layouts/, keys/, sizes/, text/, utility_buttons/, speech/, hardware_keys/, page/)
    widgets/
      button/           # GazeButton
      target/           # GazeTarget: registers an element as a snap target, static background
      pointer/          # Gaze pointer view and state
      scrollable/       # Gaze-controlled scrolling
      slider/           # GazeSlider: discrete steps as round snap targets (+ sizes, colors, track, layout)
      snap/             # Snap visuals: GazePointerRing, GazeSnapHighlight, GazeSnapHighlightBox
      switch_button/    # Toggle switch
      toggle_buttons/   # Toggle button group
      date_picker/      # Date picker
      gaze_view.dart    # GazeView base widget
      gaze_text_field.dart   # GazeTextField
      gaze_radio_button.dart # GazeRadioButton
example/                # Example app (own pubspec and tests; optional Skyle tracker input in example/lib/tracker/)
test/                   # Tests
```

## Key Architecture
- `GazeInteractiveState` (in `lib/src/gaze_interactive_state.dart`) is a thin facade that hosts and widgets talk to. It composes single-purpose classes: `GazeElementRegistry`, `GazeHitTester`, `GazePointerRegistry`, `GazeRouting`, `GazeInAppSnap`, `GazeSettingsController`, the diagnostics and the services. It owns no state of its own: the snap switches (`snapActive`, `snapRepeat`, `freeRingStyle`) live in `GazeInAppSnap`, the pointer state (`hasGaze`, rect provider, `passivePointerBuilder`) in `GazePointerRegistry`; the library widgets reach them through `state.snap` / `state.pointers`, hosts through the delegating members of the facade. Selectables are driven by the snap runtime (never entered by the hit-test sweep); every other element is entered by `GazeHitTester` when it belongs to the current route (`routeFilter`) and overlaps the pointer.
- The keyboard (`lib/src/keyboard/`) only depends on core, widgets, services, settings, theme and l10n; nothing outside it imports it (`test/architecture/layer_rules_test.dart`). It is shown with the static `GazeKeyboard.show`; its sizes are read through `gazeKeyboard*SizeProvider`, the persisted values stay in `GazeSettings`.
- Speech-to-text and the click sound sit behind `GazeSpeechInput` / `GazeSoundPlayer` (`lib/src/services/`); hosts pass their own to `GazeInteractiveState`, the defaults are the speech_to_text / audioplayers adapters (no plugin access before first use).
- Nothing under `lib/src` imports `lib/api.dart`; `api.dart` exports with explicit `show` lists only.
- Provided via `gazeInteractiveProvider` (Riverpod Provider), created with a `GazeSettingsStore`.
- User settings (dwell times, pointer style, sound, scroll factor, keyboard sizes, etc.) are one immutable `GazeSettings` (`lib/src/settings/`). `GazeSettingsController` holds the current value and saves changes through the `GazeSettingsStore`; `state.settings` (a `GazeSettingsNotifier` provider) follows it and the per-setting providers (`state.duration`, ...) select from it; that is the only way to read settings (no `currentSettings` getter), writes go through `updateSettings` / `editSettings` (`persist: false` = in memory only). `GazeSharedPreferencesSettingsStore` (the only file that imports shared_preferences) keeps the existing preference keys; `readOnly: true` is for secondary engines.
- No host-specific look, text or data in the library: colors come from `GazeTheme.of(context)` (registered in `ThemeData.extensions`, else derived from the `ColorScheme`), texts from `GazeStrings.of(context)` (a `GazeStringsScope` above), mail completions and keyboard language/platform type are `GazeKeyboardState` parameters. No `dart:io`: platform checks go through `GazePlatform` (`defaultTargetPlatform`), the system locale through `systemLocale()`.
- Generated files (`*.g.dart`, `*.freezed.dart`) are created by `build_runner`.

## Common Commands
```bash
# Run code generation (after changing Riverpod providers, freezed models, etc.)
fvm dart run build_runner build --delete-conflicting-outputs

# Run tests (package)
fvm flutter test

# Analyze code
fvm flutter analyze

# Format (the repo uses a 160-column page width, set in analysis_options.yaml)
fvm dart format .

# Example app: tests and run (from example/)
cd example && fvm flutter test
cd example && fvm flutter run -d macos
```

## Code Conventions
- Strict linting via extensive rule set in `analysis_options.yaml` (strict-casts, strict-raw-types enabled)
- `analysis_options.yaml` lists the `custom_lint` analyzer plugin, but `custom_lint` is not a dev dependency, so it does not run
- Prefer single quotes
- Prefer relative imports within `lib/`
- Prefer `const` constructors
- All public APIs are exported through `lib/api.dart` with explicit `show` clauses
- File naming: snake_case with `.dart` extension; a file is named after the public class it holds (`GazeButton` in `gaze_button.dart`, keyboard utility buttons `gaze_keyboard_copy_button.dart`); enums use `.enum.dart`, models use `.model.dart`, providers use `.provider.dart`, notifiers `.notifier.dart`, extensions `.extension.dart`
- Public naming (APPS-253): every symbol exported by `lib/api.dart` starts with `Gaze` (types; keyboard-specific ones `GazeKeyboard`) or `gaze` (functions, providers, constants); `test/architecture/layer_rules_test.dart` checks it
- Every Dart file (lib, test, example) starts with exactly this header - the copyright sign is wanted, the one deliberate exception to ASCII-only:
  ```
  //  Gaze Interactive
  //
  //  Created by the eyeV app dev team.
  //  Copyright © eyeV GmbH. All rights reserved.
  //
  ```
- Clean structure: simple classes and methods, one concept per file, clear file and folder names. Dartdoc on public classes, methods and fields, limited to the essentials (the lint `public_member_api_docs` enforces it). Layers and data flow: `ARCHITECTURE.md`.
- Generated files are committed to the repo

## Git Workflow
- Base branch for work: `dev` (branch off it, merge back into it); `main` is the release branch
- Work branches are named after the ticket: `feature/APPS-18-...`, `improvement/APPS-213-...`, `fix/APPS-...` (older: `SKYLEX-*`)
- Commit style: ticket key prefix and an imperative subject, e.g. `APPS-213: Keep example scroll indicators inside the safe area`
- `CHANGELOG.md` (Keep a Changelog) lists user-visible changes; add them under `[Unreleased]`

## Important Notes
- `test/` is excluded from static analysis (see `analysis_options.yaml`)
- `example/` is excluded from build_runner targets (see `build.yaml`)
- On Android the example reads a Skyle tracker over USB (`flutter_skyle`), so it runs over wireless debugging; a hot restart there can crash the app (APPS-238), use hot reload or a full relaunch
- The package supports macOS desktop (non-activating panel mode for eye tracker overlay)
- Audio assets are in `lib/assets/` (click.mp3, space_click.m4a)
