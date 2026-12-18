# Changelog

All notable changes to this package are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this package adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.1] - 2026-12-18

### Fixed

- **Keyboard dictation on Android (APPS-297).** Android reports the speech locales with an underscore (`de_DE`), while the keyboard asks for the BCP-47 id (`de-DE`), so the dictation locale was never found and the microphone stayed crossed out. Locale ids now match regardless of the `_` or `-` separator (`GazeSpeechLocale.matchesId`); the id passed to the recognizer is unchanged.

## [0.3.0] - 2026-12-15

### Added

- **`GazeInteractiveState.scrollSemantics` (APPS-265).** Runtime flag (not persisted, default true) with `scrollSemanticsListenable`. Set to false, the scroll views inside a `GazeScrollable` report no implicit scrolling, so iOS AssistiveTouch "Snap to Item" no longer snaps to the whole scroll area as one large element but to the elements inside it; scrolling then works by hovering the pointer over the scroll edge zones. A scroll view with its own explicit `physics` keeps its implicit scrolling.
- **`GazeInteractiveState.pointerVisible` (APPS-265).** Runtime flag (not persisted, default true) with `pointerVisibleListenable`. Set to false, every `GazePointerView` is hidden (it stays mounted and registered), for hosts operated with an OS pointer such as iOS AssistiveTouch.
- **`GazeInteractiveState.keyboardFieldSemantics` (APPS-265).** Runtime flag (not persisted, default true) with `keyboardFieldSemanticsListenable`. Set to false, the keyboard's read-only text field leaves the semantics tree, so iOS AssistiveTouch "Snap to Item" no longer selects it as a large element; the microphone button inside stays selectable.

### Changed

- **`GazeButton` is its own semantics node (APPS-265).** Its tap no longer merges into the enclosing node (a list item, a row of buttons), so iOS AssistiveTouch "Snap to Item" selects the single button instead of the whole area around it.
- **`GazeTextField` is its own semantics node (APPS-265).** The field no longer merges into the enclosing node (e.g. a whole list item), so iOS AssistiveTouch "Snap to Item" selects only the field.

## [0.2.1] - 2026-12-14

### Fixed

- **Gaze pointer freeze (APPS-274).** Every gaze sample added a subscription to `gazePointerHistoryNumberProvider` (a `ref.watch` outside of `build`), so each update got slower until the app stopped responding. The history limit is now read instead of watched.

## [0.2.0] - 2026-12-09

Summary of APPS-18 (snap-to-item, per-element dwell) and APPS-213 (clean architecture, no host-specific code).

### Added

- **Snap to item (APPS-18).** The in-app snap runtime: `GazeInteractiveState` runs a `GazeSnapEngine` over the registered gaze selectables of the current route. `GazePointerView` morphs the pointer ring into a highlight box that follows the shape of the element and contracts onto it while the user keeps looking; the element is activated through `GazeElementData.onActivate` (click sound, then `onTap`) when the dwell completed. Only elements that are really on screen are snapped (painted, `TickerMode` enabled, not offstage, not below an opaque route).
  - Public API: `GazeSnapEngine`, `GazeSnapConfig`, `GazeSnapUpdate`, `GazeSnapTarget` (optional `borderRadius`), `GazeSnapResolver`, `GazeRectSnapResolver`, `GazeSnapCandidate`, `GazeSnapFire`, the visuals `GazePointerRing`, `GazeSnapMorph`, `GazeSnapHighlightBox`, `GazeSnapHighlight`, and `GazePointerStyle` (size, color, border width, opacity, center dot).
  - `GazeInteractiveState.snapActive` (false for external snap hosts: no engine, no highlight, the plain pointer), `snapRepeat`, `snapView`, `snapActiveListenable`, `freeRingStyle`, `refreshBounds()`.
  - `GazeElementData.reselectable` (keyboard-key style repeat), `visualBorderRadius`; the pointer view feeds the snap with the raw gaze when no pointer called `onPointerMove`, and only one `GazePointerView` draws the highlight when several are mounted.
- **Per-element dwell time (APPS-18).** `GazeDwellGroup` (`standard`, `keyboard`), `GazeElementData.dwellMs` / `dwellGroup`, `dwellMs` overrides on all selectable widgets, the persisted keyboard dwell `keyboardDuration` (starts with the stored default dwell for existing users), `GazeInteractiveState.dwellFor` / `dwellForGroup`, `GazeSettings.dwellMsFor`.
- **Settings layer (APPS-214).** `GazeSettings` (immutable value with defaults and `copyWith`), `GazeSettingsStore` (`load` / `save`), `GazeSharedPreferencesSettingsStore(prefs, {readOnly})` (keeps the existing preference keys), `GazeInMemorySettingsStore`, `GazeSettingsNotifier`, `GazeInteractiveState.settings` / `currentSettings` / `settingsListenable` / `updateSettings` / `editSettings` / `pointerStyleSetting`.
- **Services behind interfaces (APPS-216).** `GazeSpeechInput` (default: a speech_to_text adapter) with `GazeSpeechLocale`, `GazeSoundPlayer` (default: an audioplayers adapter), `GazeInteractiveState({speechInput, soundPlayer})`, `playClickSound`. Both defaults touch their plugin only on first use.
- **Theme and strings (APPS-215).** `GazeTheme` (`ThemeExtension`, `GazeTheme.of`, `fromColorScheme`, `contentOn(background)` = the readable content color the keyboard uses on a background, picked by contrast), `GazeStrings` (English defaults for every user-visible text), `GazeStringsScope`, `GazeKeyboardState.mailCompletions` / `defaultMailCompletions`, `GazeKeyboardLanguage.fromLocale` / `GazeKeyboardLanguage.system`.
- **`GazeSlider` (APPS-236):** discrete steps, each a round snap target (`GazeSlider.range`, `stepBuilder`, `GazeSliderStep`, `axis`, `GazeSliderSizes`); colors from `GazeTheme`.
- **`GazeSlider.defaultValue`:** an optional default step; while the value differs, that step shows a reset icon instead of its label and selecting it resets the slider.
- **Documentation (APPS-218):** README, `ARCHITECTURE.md`, dartdoc for the whole public API and the lint `public_member_api_docs`.
- Unit tests for the registry, hit tester, sweep gate, pointer registry, services, settings, theme, slider and the layer rules (`test/architecture/layer_rules_test.dart`).

### Changed

- **Architecture (APPS-216, APPS-217).** `GazeInteractiveState` (`lib/src/gaze_interactive_state.dart`) is a thin facade over single-purpose classes: `GazeElementRegistry`, `GazeBoundsRefresher`, `GazeHitTester`, `GazeSweepGate`, `GazePointerRegistry`, `GazeIdleTimer`, `GazeRouting`, `GazeInAppSnap`, the diagnostics and the services. Generic code is free of host-specific look, text and data and of `dart:io`.
- The English and German mobile editor keyboards have one tall Enter key (one unit wide) spanning the last two rows at the right edge (`GazeKeyboardRowSpan`, internal). English: the keys of the last row move one unit to the right, the `"` of the signs layer moves to the z key and the bullet of the #+= layer to the m key. German: the a-umlaut moves to the end of the last row. Long key labels scale down to fit their key.
- BREAKING: `GazeInteractiveState({required GazeSettingsStore settingsStore, Logger? logger})` replaces `sharedPreferences` and `persistSettings`. Migrate with `GazeSharedPreferencesSettingsStore(prefs)` (`readOnly: true` instead of `persistSettings: false`). Defaults are no longer written to the preferences on first read.
- BREAKING: the per-setting providers (`duration`, `keyboardDuration`, `recoverTime`, `scrollFactor`, ...) are read-only selections of `settings`; change settings with `ref.read(state.settings.notifier).edit((s) => s.copyWith(duration: 1500))`. The pointer settings `pointerColorPassive`, `pointerSize` and `pointerOpacity` are replaced by `GazeSettings.pointerStyle` (provider `pointerStyleSetting`); `pointerStyle` / `pointerStyleListenable` are no longer nullable.
- BREAKING: `GazeSelectionAnimation` / `GazeSelectionAnimationProperties` are renamed to `GazeTarget` / `GazeTargetProperties`. The widget only registers its child as snap target and paints the static background; selectables are driven by the snap engine, the hit-test sweep never enters them.
- BREAKING: the keyboard is a self-contained layer `lib/src/keyboard/`. `GazeKeyboard` is no longer a singleton: use the static `GazeKeyboard.show(context, state, before, onBack, onDismissed)` and `GazeKeyboard.isShown`.
- BREAKING: the keyboard size providers moved off `GazeInteractiveState`: `gazeKeyboardFontSizeProvider`, `gazeKeyboardIconSizeProvider`, `gazeKeyboardUtilityFontSizeProvider`, `gazeKeyboardUtilityIconSizeProvider` and the `gazeKeyboardComputed...Provider`s. The persisted values stay in `GazeSettings`. The size constants moved to `keyboard/sizes/` (still exported).
- BREAKING: `TextEditingControllerExtension` is split into `GazeTextEdits`, `GazeTextCursor` and `GazeTextGraphemes`; the layouts of the former `Keyboards` class (now `GazeKeyboardLayouts`) are top-level functions (`germanDesktopLayout`, ...); `GazeKey.validCharacters` is gone.
- BREAKING: no Skyle look, text or data. `tealColor`, `surfaceColor`, `deleteButtonColor`, `deleteButtonTextColor`, `textDisabledColor` and `disabledBaseButtonColor` are removed: register a `GazeTheme` in `ThemeData.extensions` (`accent` = old `tealColor`, `surface` = old `surfaceColor`, `destructive` = old `deleteButtonColor`). `GazeKey` takes `Color? color` and `accent`; `GazeScrollableIndicatorState.iconColor` takes the `GazeTheme`.
- `GazeTheme` has no `onAccent` / `onDestructive`: content colors on keys and buttons are picked by contrast (`GazeTheme.contentOn`).
- BREAKING: every user-visible text comes from `GazeStrings`: the `label` of the keyboard utility buttons and `cancelLabel` / `selectLabel` of `GazeDatePicker` are nullable (null = `GazeStrings`). `GazeKeyboardState.mailCompletions` replaces the built-in mail list; `GazeKeyboardState.language` defaults to `GazeKeyboardLanguage.system`.
- BREAKING: the speech-to-text providers run on `GazeInteractiveState.speechInput` (`gazeKeyboardSpeechToTextProvider` holds a `GazeSpeechInput`, `gazeKeyboardSpeechToTextLocalesProvider` yields `List<GazeSpeechLocale>`). `GazeInteractiveState` no longer sets `AudioCache.instance.prefix` in its constructor.
- BREAKING (APPS-245): the key content is typed. `GazeKey.content` is a sealed `GazeKeyContent` instead of `Object`: `GazeKeyText('q')` / `GazeKeyIcon(Icons.keyboard_hide)` for one label, `GazeKeyVariants` for the layers (normal, shift, signs, signs shift), built with `GazeKeyVariants.chars('q', 'Q', '1', '[')`, `GazeKeyVariants.icons(...)` or the general constructor (labels `GazeKeyLabel`, `GazeKeyLabel.blank` for an empty cell). The old `['q', 'Q', '1', '[']` lists become `GazeKeyVariants.chars('q', 'Q', '1', '[')`; the `stacked` flag of `GazeKey` is replaced by `GazeKeyVariants.stackedChars('.', ',')` / `GazeKeyVariants(stacked: true)`. `Text` widgets are no longer accepted as key content. `GazeKeyboardState.onKey` receives `String? data` instead of `Object?`.
- BREAKING (APPS-247): the keyboard utility buttons share one implementation (`GazeKeyboardUtilitySpecButton`, internal) and one controller-text provider per keyboard (`GazeKeyboardState.controllerTextProvider`, `canUndoProvider`, `canRedoProvider`) instead of one provider per widget instance. `GazeKeyboardDeleteAllButton` no longer takes `controller` / `route` (it uses the ones of its `state`), the delete, delete word and select buttons now honor `textStyle`, an empty `label` shows the icon alone on every utility button, and `GazeKeyboardState.withProvider` is removed.
- BREAKING: `lib/api.dart` uses explicit `show` lists. Hidden internals: `GazeShape`, `GazePointerUtil`, the pointer view providers (`pointerSizeProvider`, ...), the keyboard color constants, `KeyboardTextFieldStatus` and the speech status providers. `gazePointerAlwaysVisibleProvider` and `gazePointerHistoryNumberProvider` stay exported. More internals are hidden, see Removed (APPS-249).
- The sweep enters every non-selectable element of the current route that overlaps the inner area of the pointer; `routeFilter` decides which elements belong to the route. `GazeSelectableData.onGazeEnter` / `onGazeLeave` are optional.
- `GazePointerView` draws the snap highlight while `snapActive` is on and always at the full style opacity while an element is snapped. The idle timer (no gaze for 100 ms) drops the held target; the `recoverTime` setting is the recovery wait of the snap engine for repeats.
- The click sound reads the current settings; `GazeView` and the text field keep a stable `GlobalKey` in their `State`.
- Example app reworked: category pages (Pointer & Snap, Buttons, Keyboards, Settings), its own theme with a `GazeTheme`, `GazeSlider` controls, keyboard size previews; mouse and touch are the gaze input.
- BREAKING: `GazeTextCursor.moveCursorLeft` and `moveCursorRight` swapped names, so `moveCursorLeft` now moves toward the start of the text.
- Hardware keyboard input into the gaze keyboard text field also works on iOS and Android in debug builds (simulator / emulator), with Cmd shortcuts on iOS. Release builds keep mobile off, because assistive switches often pose as hardware keyboards. `gazeHardwareKeysSupported` and `gazeHardwareKeyActionFor` take a `debug` flag (default `kDebugMode`).
- The date picker, the toggle buttons and the text field suffix button take their colors from `GazeTheme` (accent, `contentOn`, disabled colors), no longer from `ThemeData.primaryColor` / `ColorScheme`; the date picker texts use the panel content color instead of `primaryTextTheme` colors.
- BREAKING (APPS-253): consistent public names. Every symbol exported by `lib/api.dart` starts with `Gaze` (types) or `gaze` (functions, providers, constants); keyboard-specific types use the `GazeKeyboard` prefix. No deprecated aliases, enum values are unchanged. Old -> new:
  - keyboard: `Language` -> `GazeKeyboardLanguage`, `KeyboardType` -> `GazeKeyboardType`, `KeyboardPlatformType` -> `GazeKeyboardPlatformType`, `Keyboards` -> `GazeKeyboardLayouts`, `ScrollCalculator` -> `GazeKeyboardScrollCalculator`, `TextEditingControllerExtension` -> `GazeTextEdits`
  - keyboard utility buttons: `CopyButton`, `CutButton`, `DeleteButton`, `DeleteAllButton`, `DeleteWordButton`, `MicrophoneButton`, `MoveCursorUpButton`, `MoveCursorDownButton`, `MoveCursorLeftButton`, `MoveCursorRightButton`, `PasteButton`, `RedoButton`, `SelectButton`, `UndoButton` -> the same names with the prefix `GazeKeyboard` (`GazeKeyboardCopyButton`, ...)
  - click sound: `SoundType` -> `GazeClickSoundType`, `SoundVolume` -> `GazeClickSoundVolume`, `buttonMaybePlaySoundProvider` -> `gazeButtonMaybePlaySoundProvider`
  - speech providers: `keyboardSpeechToTextProvider`, `keyboardSpeechToTextAvailableProvider`, `keyboardSpeechToTextLocaleProvider`, `keyboardSpeechToTextLocalesProvider` -> the same with the prefix `gazeKeyboardSpeechToText...`
  - notifiers and text field: `BoolNotifier` -> `GazeBoolNotifier`, `SimpleNotifier` -> `GazeSimpleNotifier`, `StyleableTextFieldController` -> `GazeStyleableTextFieldController`, `TextPartStyleDefinition` -> `GazeTextPartStyleDefinition`
  - settings stores: `InMemoryGazeSettingsStore` -> `GazeInMemorySettingsStore`, `SharedPreferencesGazeSettingsStore` -> `GazeSharedPreferencesSettingsStore`
  - snap: `RectSnapResolver` -> `GazeRectSnapResolver`, `SnapHighlightBox` -> `GazeSnapHighlightBox`, `SnapMorph` -> `GazeSnapMorph`, `snapMorphDuration` -> `gazeSnapMorphDuration`, `snapMorphEased` -> `gazeSnapMorphEased`
  - Library files follow their class (`widgets/button/button.dart` -> `gaze_button.dart`, `widgets/view.dart` -> `gaze_view.dart`, ...), enums end in `.enum.dart`, providers in `.provider.dart`. Only `lib/api.dart` is public, so hosts are not affected by the file names.
- BREAKING (APPS-250): `GazeInteractiveState` is a thin facade again; the snap and pointer state moved into their parts and settings have one read path, the `settings` provider with its per-setting providers.
  - Settings: `currentSettings` and `settingsListenable` are removed, read `ref.watch(state.settings)` / `ref.read(state.settings)` or a per-setting provider (`state.duration`, ...). `pointerStyle` (getter and setter) and `pointerStyleListenable` are removed: read `state.pointerStyleSetting`, set the in-memory style with `state.editSettings((s) => s.copyWith(pointerStyle: style), persist: false)`. `dwellFor` and `dwellForGroup` are removed: use `ref.read(state.settings).dwellMsFor(group, overrideMs: ...)` (`GazeSettings.dwellMsFor`). The unused `fixationRadius` provider is removed: use `state.settings.select((s) => s.fixationRadius)`. `updateSettings` / `editSettings` stay.
  - Snap (now in `GazeInAppSnap`, `lib/src/snap/`): the flags `snapActive` / `snapRepeat`, the `freeRingStyle` and the "fed by the pointer" bookkeeping live there. `state.snapActive`, `snapRepeat`, `snapView`, `snapActiveListenable` and `freeRingStyle` stay as delegates; `snapViewport`, `placeInitialGaze`, `resetSnap()` and `freeRingStyleListenable` are removed (library internals, reachable through `state.snap`: `snap.targets.viewport`, `snap.placeRawGaze(position)`, `snap.reset()`, `snap.freeRingStyle`).
  - Pointer (now in `GazePointerRegistry`, `lib/src/pointer/`): `hasGaze`, the pointer rect provider and `passivePointerBuilder` live there. `state.currentRectStateProvider` and `state.passivePointerBuilder` stay as delegates; `hasGaze`, `currentPointerIsCustom` and `isSnapHighlightOwner(key)` are removed (library internals, reachable through `state.pointers`: `pointers.hasGaze`, `pointers.currentIsCustom`, `pointers.isSnapHighlightOwner(key)`).

### Removed

- BREAKING: `GazeInteractiveState.predicate` and `PredicateReturnState` (use `routeFilter`).
- BREAKING: the active pointer type: `GazePointerType.active`, `GazePointerState.action` / `onAction`, `GazePointerAction`, `GazeInteractiveState.onFixation`, `GazePointerData.onFixation` / `onIdle` and the fixation animation providers. `GazePointerType` keeps `passive` and `history`.
- BREAKING: the dwell fill animation of the former `GazeSelectionAnimation` (`GazeSelectionAnimationType`, `animationColor`, `recoverDuration`, the gaze border); the highlight box of the pointer view is the dwell feedback.
- BREAKING: `snappable` everywhere (`GazeElementData`, widget properties, `GazeView`), `reselectableCount` and the persisted `reselectionNumberOfLetterKeys` setting, `gazeHitBorderRadius` (the snap resolves targets by rectangle, `gazeHitInsets` stays), `GazeElementData.onScroll`.
- BREAKING: `maybePlayButtonClickSound` (use `playClickSound`; `gazeButtonMaybePlaySoundProvider` stays), the static `SoundPlayerUtil` (now `AudioplayersGazeSoundPlayer`), `GazePoint`, `Responsive`, `reportElementError`, `gazeHitRect`, the unused min/max constants of pointer opacity, fixation radius and reselection acceleration.
- BREAKING: `LocalStoreNotifier` and all `GazeInteractive...LocalNotifier` classes, `sharedPreferences`, `persistSettings`, `derivedPointerStyle()` and the pointer setting `pointerColorActive`.
- BREAKING: the unused `GazeSwitchButtonProperties.innerPadding` and `GazeKey.altStr`, `ctrlStr`, `heightRatio` and `onBack`.
- BREAKING (APPS-249): `lib/api.dart` no longer exports these internals; hosts do not need them, library tests import them from `lib/src`:
  - keyboard: `GazeKeyboardHardwareKeys` (part of `GazeKeyboardTextWidget`), `GazeTextGraphemes`, `gazeInteractiveDefaultKeyboardFontSize`, `gazeInteractiveDefaultKeyboardIconSize`, `gazeInteractiveDefaultKeyboardUtilityFontSize`, `gazeInteractiveDefaultKeyboardUtilityIconSize` (fallbacks of the auto sizing; read the effective sizes from the `gazeKeyboardComputed...Provider`s, the min / max constants stay).
  - scrolling: `GazeScrollableImpl`, `GazeScrollableIndicatorState` (use `GazeScrollable`).
  - snap: `distanceToRectEdge`, `rectIntersectionOverUnion`, `gazeLeftSnapFire`, `isSameSnapSpot`, `snapDwellStartMs` (applied by `GazeSnapEngine` itself), `gazeSnapHopDuration`, `GazePointerCenterDot` (drawn by `GazePointerRing` and `GazeSnapMorph`).
  - settings and services: `GazeSettingsController` (use `GazeInteractiveState.settings` / `updateSettings` / `editSettings`), `AudioplayersGazeSoundPlayer` and `SpeechToTextGazeSpeechInput` (the defaults of `GazeInteractiveState`; implement `GazeSoundPlayer` / `GazeSpeechInput` for your own), `gazeInteractiveDefaultClickSoundType`, `gazeInteractiveDefaultFixationRadius`, `gazeInteractiveDefaultReselectionAcceleration` (read the defaults from `const GazeSettings()`).
  - unused: `GazeSwitchButtonState`, `GazeTextPartStyleDefinitions`.

### Fixed

- **`GazeDatePicker` range:** `initialDate` outside `firstDate` / `lastDate` is asserted and clamped into the range (the picker no longer opens with every day disabled); month paging and year picks can no longer leave the range, and a picked or paged date is kept inside it. Paging from a 29th-31st no longer skips a month.
- **Initial pointer position:** before the first gaze sample (mouse/touch use without an eye tracker) the pointer ring and its drag area start together at `GazePointerView.initialPosition` (default (200, 200), clamped to the view) instead of the ring in the top-left corner and the drag area elsewhere.
- **Snap while scrolling:** a snapped button that scrolls but stays under the gaze keeps its dwell (the snap follows it); only one that scrolled away from under the gaze starts over. `GazeScrollable` no longer remounts its content (and jumps back to the top) when its parent rebuilds.
- **`GazeSwitchButtonProperties.borderRadius`:** sets the shape of the switch and of its snap box (default unchanged: radius 20); the snap box now follows the switch shape instead of being rectangular.
- The snap used stale element bounds after a transform moved elements without repainting them (route slide-in, scale / slide animations behind a `RepaintBoundary`). Bounds are re-measured while an animation runs, once after it settled and after a route change; `GazeBoundsReporter` reports on every paint.
- `GazeRadioButton` has a round hit area, so the snap box is a circle around the round control.
- **Keyboard colors:** every key and button takes its colors from `GazeTheme` only (shift, 123 and hide no longer use `ThemeData.primaryColor`); delete buttons use `destructive`; label and icon get a readable color computed from the real background (`onColor`, no accent special case); disabled keys and utility buttons share one look (`disabledButton` background, `disabledContent` icon and label, not gaze interactive) via the new `GazeKeyboardUtilityBaseButton.disabled`.
- **Snap highlight position (APPS-243):** the highlight is converted to local coordinates at paint time, so it stays on the element after a layout change, and a hot reload or tree change no longer throws "Cannot get renderObject of inactive element".
- **Keyboard cursor up:** the button only calls `GazeKeyboardState.onMoveCursorUp`; it no longer also moves the caret one character towards the end of the text.
- **`GazeView` horizontal scroll speed:** the left and right scroll areas now grow in speed towards the outer edge, like the top and bottom ones and like `GazeScrollable`.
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
