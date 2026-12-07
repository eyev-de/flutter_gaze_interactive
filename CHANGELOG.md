# Changelog

All notable changes to this package are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this package adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

Planned as 0.2.0. Summary of APPS-18 (snap-to-item, per-element dwell) and APPS-213 (clean architecture, no host-specific code).

### Added

- **Snap to item (APPS-18).** The in-app snap runtime: `GazeInteractiveState` runs a `GazeSnapEngine` over the registered gaze selectables of the current route. `GazePointerView` morphs the pointer ring into a highlight box that follows the shape of the element and contracts onto it while the user keeps looking; the element is activated through `GazeElementData.onActivate` (click sound, then `onTap`) when the dwell completed. Only elements that are really on screen are snapped (painted, `TickerMode` enabled, not offstage, not below an opaque route).
  - Public API: `GazeSnapEngine`, `GazeSnapConfig`, `GazeSnapUpdate`, `GazeSnapTarget` (optional `borderRadius`), `GazeSnapResolver`, `RectSnapResolver`, `GazeSnapCandidate`, `GazeSnapFire`, the geometry and re-arm helpers, the visuals `GazePointerRing`, `GazePointerCenterDot`, `SnapMorph`, `SnapHighlightBox`, `GazeSnapHighlight`, and `GazePointerStyle` (size, color, border width, opacity, center dot).
  - `GazeInteractiveState.snapActive` (false for external snap hosts: no engine, no highlight, the plain pointer), `snapRepeat`, `snapView`, `snapActiveListenable`, `pointerStyle`, `pointerStyleListenable`, `resetSnap()`, `refreshBounds()`.
  - `GazeElementData.reselectable` (keyboard-key style repeat), `visualBorderRadius`; the pointer view feeds the snap with the raw gaze when no pointer called `onPointerMove`, and only one `GazePointerView` draws the highlight when several are mounted.
- **Per-element dwell time (APPS-18).** `GazeDwellGroup` (`standard`, `keyboard`), `GazeElementData.dwellMs` / `dwellGroup`, `dwellMs` overrides on all selectable widgets, the persisted keyboard dwell `keyboardDuration` (starts with the stored default dwell for existing users), `GazeInteractiveState.dwellFor` / `dwellForGroup`, `GazeSettings.dwellMsFor`.
- **Settings layer (APPS-214).** `GazeSettings` (immutable value with defaults and `copyWith`), `GazeSettingsStore` (`load` / `save`), `SharedPreferencesGazeSettingsStore(prefs, {readOnly})` (keeps the existing preference keys), `InMemoryGazeSettingsStore`, `GazeSettingsController`, `GazeSettingsNotifier`, `GazeInteractiveState.settings` / `currentSettings` / `settingsListenable` / `updateSettings` / `editSettings` / `pointerStyleSetting`.
- **Services behind interfaces (APPS-216).** `GazeSpeechInput` (default `SpeechToTextGazeSpeechInput`) with `GazeSpeechLocale`, `GazeSoundPlayer` (default `AudioplayersGazeSoundPlayer`), `GazeInteractiveState({speechInput, soundPlayer})`, `playClickSound`. Both defaults touch their plugin only on first use.
- **Theme and strings (APPS-215).** `GazeTheme` (`ThemeExtension`, `GazeTheme.of`, `fromColorScheme`), `GazeStrings` (English defaults for every user-visible text), `GazeStringsScope`, `GazeKeyboardState.mailCompletions` / `defaultMailCompletions`, `Language.fromLocale` / `Language.system`.
- **`GazeSlider` (APPS-236):** discrete steps, each a round snap target (`GazeSlider.range`, `stepBuilder`, `GazeSliderStep`, `axis`, `GazeSliderSizes`); colors from `GazeTheme`.
- **Documentation (APPS-218):** README, `ARCHITECTURE.md`, dartdoc for the whole public API and the lint `public_member_api_docs`.
- Unit tests for the registry, hit tester, sweep gate, pointer registry, services, settings, theme, slider and the layer rules (`test/architecture/layer_rules_test.dart`).

### Changed

- **Architecture (APPS-216, APPS-217).** `GazeInteractiveState` (`lib/src/gaze_interactive_state.dart`) is a thin facade over single-purpose classes: `GazeElementRegistry`, `GazeBoundsRefresher`, `GazeHitTester`, `GazeSweepGate`, `GazePointerRegistry`, `GazeIdleTimer`, `GazeRouting`, `GazeInAppSnap`, the diagnostics and the services. Generic code is free of host-specific look, text and data and of `dart:io`.
- BREAKING: `GazeInteractiveState({required GazeSettingsStore settingsStore, Logger? logger})` replaces `sharedPreferences` and `persistSettings`. Migrate with `SharedPreferencesGazeSettingsStore(prefs)` (`readOnly: true` instead of `persistSettings: false`). Defaults are no longer written to the preferences on first read.
- BREAKING: the per-setting providers (`duration`, `keyboardDuration`, `recoverTime`, `scrollFactor`, ...) are read-only selections of `settings`; change settings with `ref.read(state.settings.notifier).edit((s) => s.copyWith(duration: 1500))`. The pointer settings `pointerColorPassive`, `pointerSize` and `pointerOpacity` are replaced by `GazeSettings.pointerStyle` (provider `pointerStyleSetting`); `pointerStyle` / `pointerStyleListenable` are no longer nullable.
- BREAKING: `GazeSelectionAnimation` / `GazeSelectionAnimationProperties` are renamed to `GazeTarget` / `GazeTargetProperties`. The widget only registers its child as snap target and paints the static background; selectables are driven by the snap engine, the hit-test sweep never enters them.
- BREAKING: the keyboard is a self-contained layer `lib/src/keyboard/`. `GazeKeyboard` is no longer a singleton: use the static `GazeKeyboard.show(context, state, before, onBack, onDismissed)` and `GazeKeyboard.isShown`.
- BREAKING: the keyboard size providers moved off `GazeInteractiveState`: `gazeKeyboardFontSizeProvider`, `gazeKeyboardIconSizeProvider`, `gazeKeyboardUtilityFontSizeProvider`, `gazeKeyboardUtilityIconSizeProvider` and the `gazeKeyboardComputed...Provider`s. The persisted values stay in `GazeSettings`. The size constants moved to `keyboard/sizes/` (still exported).
- BREAKING: `TextEditingControllerExtension` is split into `TextEditingControllerExtension`, `GazeTextCursor` and `GazeTextGraphemes`; the `Keyboards.*` layouts are top-level functions (`germanDesktopLayout`, ...); `GazeKey.validCharacters` is gone.
- BREAKING: no Skyle look, text or data. `tealColor`, `surfaceColor`, `deleteButtonColor`, `deleteButtonTextColor`, `textDisabledColor` and `disabledBaseButtonColor` are removed: register a `GazeTheme` in `ThemeData.extensions` (`accent` = old `tealColor`, `surface` = old `surfaceColor`, `destructive` = old `deleteButtonColor`). `GazeKey` takes `Color? color` and `accent`; `GazeScrollableIndicatorState.iconColor` takes the `GazeTheme`.
- BREAKING: every user-visible text comes from `GazeStrings`: the `label` of the keyboard utility buttons and `cancelLabel` / `selectLabel` of `GazeDatePicker` are nullable (null = `GazeStrings`). `GazeKeyboardState.mailCompletions` replaces the built-in mail list; `GazeKeyboardState.language` defaults to `Language.system`.
- BREAKING: the speech-to-text providers run on `GazeInteractiveState.speechInput` (`keyboardSpeechToTextProvider` holds a `GazeSpeechInput`, `keyboardSpeechToTextLocalesProvider` yields `List<GazeSpeechLocale>`). `GazeInteractiveState` no longer sets `AudioCache.instance.prefix` in its constructor.
- BREAKING: `lib/api.dart` uses explicit `show` lists. Hidden internals: `GazeShape`, `GazePointerUtil`, the pointer view providers (`pointerSizeProvider`, ...), the keyboard color constants, `KeyboardTextFieldStatus` and the speech status providers. `gazePointerAlwaysVisibleProvider` and `gazePointerHistoryNumberProvider` stay exported.
- The sweep enters every non-selectable element of the current route that overlaps the inner area of the pointer; `routeFilter` decides which elements belong to the route. `GazeSelectableData.onGazeEnter` / `onGazeLeave` are optional.
- `GazePointerView` draws the snap highlight while `snapActive` is on and always at the full style opacity while an element is snapped. The idle timer (no gaze for 100 ms) drops the held target; the `recoverTime` setting is the recovery wait of the snap engine for repeats.
- The click sound reads `currentSettings`; `GazeView` and the text field keep a stable `GlobalKey` in their `State`.
- Example app reworked: category pages (Pointer & Snap, Buttons, Keyboards, Settings), its own theme with a `GazeTheme`, `GazeSlider` controls, keyboard size previews and an optional Skyle gRPC gaze input (extra dependency in `example/pubspec.yaml` only).
- BREAKING: `GazeTextCursor.moveCursorLeft` and `moveCursorRight` swapped names, so `moveCursorLeft` now moves toward the start of the text.

### Removed

- BREAKING: `GazeInteractiveState.predicate` and `PredicateReturnState` (use `routeFilter`).
- BREAKING: the active pointer type: `GazePointerType.active`, `GazePointerState.action` / `onAction`, `GazePointerAction`, `GazeInteractiveState.onFixation`, `GazePointerData.onFixation` / `onIdle` and the fixation animation providers. `GazePointerType` keeps `passive` and `history`.
- BREAKING: the dwell fill animation of the former `GazeSelectionAnimation` (`GazeSelectionAnimationType`, `animationColor`, `recoverDuration`, the gaze border); the highlight box of the pointer view is the dwell feedback.
- BREAKING: `snappable` everywhere (`GazeElementData`, widget properties, `GazeView`), `reselectableCount` and the persisted `reselectionNumberOfLetterKeys` setting, `gazeHitBorderRadius` (the snap resolves targets by rectangle, `gazeHitInsets` stays), `GazeElementData.onScroll`.
- BREAKING: `maybePlayButtonClickSound` (use `playClickSound`; `buttonMaybePlaySoundProvider` stays), the static `SoundPlayerUtil` (now `AudioplayersGazeSoundPlayer`), `GazePoint`, `Responsive`, `reportElementError`, `gazeHitRect`, the unused min/max constants of pointer opacity, fixation radius and reselection acceleration.
- BREAKING: `LocalStoreNotifier` and all `GazeInteractive...LocalNotifier` classes, `sharedPreferences`, `persistSettings`, `derivedPointerStyle()` and the pointer setting `pointerColorActive`.
- BREAKING: the unused `GazeSwitchButtonProperties.innerPadding` and `GazeKey.altStr`, `ctrlStr`, `heightRatio` and `onBack`.

### Fixed

- The snap used stale element bounds after a transform moved elements without repainting them (route slide-in, scale / slide animations behind a `RepaintBoundary`). Bounds are re-measured while an animation runs, once after it settled and after a route change; `GazeBoundsReporter` reports on every paint.
- `GazeRadioButton` has a round hit area, so the snap box is a circle around the round control.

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
