# Changelog

All notable changes to this package are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this package adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- The in-app snap only snaps onto elements that are really on screen: only the elements containing the gaze (and the held one within the exit radius)
  are considered per sample, and each must have `TickerMode` enabled and be painted by all its ancestors, so elements of an `Offstage` subtree, a hidden
  `IndexedStack` child or a route below an opaque route are never snapped or activated. No hit test, so pointer sprites and click-through hosts do not
  hide buttons.
- `GazeInteractiveState` feeds the snap runtime with the raw gaze when the current pointer view did not call `onPointerMove` for a sample (custom pointer
  pages, no pointer view), and only one library `GazePointerView` draws the snap highlight when several are mounted (`isSnapHighlightOwner`: an
  app-level view outside any route wins, else the topmost one on an active route); while a custom pointer page is current it draws only the box.
- The snap box of the pointer view is always drawn at the full style opacity while an element is snapped: `GazePointerState.absoluteOpacityValue` dims
  the free ring only (and 0 builds an invisible view that draws nothing but still feeds the gaze).
- Snap highlight takes the shape of the snapped element: new optional `borderRadius` on `GazeSnapTarget`, `visualBorderRadius` on `GazeElementData` (set from `GazeTargetProperties.borderRadius`), `targetBorderRadius` on `GazeSnapViewState` / `GazeSnapHighlight` and `borderRadius` + `outset` on `SnapMorph` / `SnapHighlightBox`; the box is concentric to the element (element radius plus the dwell outset), null keeps the fixed radius.
- In-app snap-to-item: `GazeInteractiveState` runs a `GazeSnapEngine` over the registered gaze selectables of the current route. The pointer view morphs
  the pointer ring into a highlight box on the element under the gaze and the element is activated through `GazeElementData.onActivate` once its
  dwell completed (click sound and `onTap` as before). New public API: `GazeSnapEngine`, `GazeSnapConfig`, `GazeSnapUpdate`, `GazeSnapTarget`,
  `GazeSnapResolver`, `RectSnapResolver`, `GazeSnapCandidate`, `GazeSnapFire`, the geometry / re-arm helpers, the visuals `GazePointerRing`,
  `GazePointerCenterDot`, `SnapMorph`, `SnapHighlightBox`, `GazeSnapHighlight` and `GazePointerStyle`.
- `GazeInteractiveState.snapActive` (runtime flag, default true; false for engines whose gaze is snapped by an external driver: no engine, no highlight,
  no gaze activation, the plain passive pointer), `pointerStyle` (the pointer style of the settings; setting it changes it in memory only), `snapRepeat`,
  `snapView` (`GazeSnapViewState`: target rect, raw gaze, progress, fire tick), `snapActiveListenable`, `pointerStyleListenable`
  and `resetSnap()`.
- `GazeElementData.reselectable` / `GazeSelectableData(reselectable:)`: keyboard-key style repeat of the snap engine.
- Per-element dwell time: `GazeElementData.dwellMs` (override, `null` = none) and `GazeElementData.dwellGroup`; `GazeTarget` registers
  both. Widget-level `dwellMs` overrides on `GazeTextField`, `GazeSwitchButton`, `GazeToggleButton(s)`, `GazeRadioButton`, `GazeDatePicker`, `GazeKey`
  and `GazeKeyboardUtilityBaseButton`; `GazeButtonProperties.dwellGroup` and `GazeTargetProperties.dwellGroup`.
- `GazeDwellGroup` (`standard`, `keyboard`). The keyboard keys and utility buttons use the keyboard group.
- Persisted keyboard dwell setting `GazeInteractiveState.keyboardDuration` (key `gazeInteractiveKeyboardDuration`). When it was never stored it starts
  with the stored default dwell (`gazeInteractiveDuration`), so existing users keep their timing.
- `GazeInteractiveState.dwellForGroup` / `dwellFor`: resolve the dwell time (element override, then keyboard dwell for the keyboard group, then default dwell).
- Settings layer `lib/src/settings/`: the immutable value object `GazeSettings` (every setting as a typed field with its default, `copyWith`, `==`), the interface `GazeSettingsStore` (`load()` / `save()`), `SharedPreferencesGazeSettingsStore(prefs, {readOnly})` (reads and writes exactly the preference keys used so far, keeps the keyboard dwell migration, never rewrites a stored value on load, saves only changed keys, `readOnly` never writes: for secondary overlay engines) and `InMemoryGazeSettingsStore` (tests, examples). `GazeSettingsController` (holds the value, saves through the store, `persist: false` for in-memory changes) and `GazeSettingsNotifier` are exported as well.
- `GazeInteractiveState.settings` (`NotifierProvider<GazeSettingsNotifier, GazeSettings>`, change it with `notifier.update` / `notifier.edit`), `currentSettings`, `settingsListenable`, `updateSettings` / `editSettings` (usable before the first frame) and `pointerStyleSetting`.
- `GazeSettings.pointerStyle` (a `GazePointerStyle`): the source of the snap pointer look. It maps onto the preference keys `gazeInteractiveGazePointerColorPassive` / `...Size` / `...Opacity`; border width and center dot are not persisted.

### Changed

- Gaze selectables (`GazeButton`, keyboard keys, toggle buttons, text field, switch, radio, date picker) are driven by the snap engine instead of the
  hit-test sweep. The sweep still enters all other elements (`GazeView`, scrollables, non-interactive selectables); while `snapActive` is on it does not
  enter gaze-interactive selectables and a custom `predicate` is not asked about them. The snap targets use the element bounds grown by `gazeHitInsets`
  (the hit shape corner radius `gazeHitBorderRadius` only applies while `snapActive` is off).
- The idle timer (no gaze for 100 ms) drops the held snap target; a route change or `active == false` resets the engine.
- `GazePointerView` draws the snap highlight instead of the passive circle while `snapActive` is on; `GazeToggleButtons` segments pick a readable content
  color themselves.
- `GazeSelectableData.onGazeEnter` / `onGazeLeave` are optional.
- BREAKING: `GazeSelectionAnimation` and `GazeSelectionAnimationProperties` are renamed to `GazeTarget` and `GazeTargetProperties` (file
  `lib/src/widgets/target/gaze_target.dart`, no deprecated aliases): the widget only registers its child as a snap target and paints the static
  background now. `GazeTarget` is exported from `api.dart` as before.
- BREAKING: `GazeInteractiveState({required GazeSettingsStore settingsStore, Logger? logger})` replaces `sharedPreferences` and `persistSettings`; no code outside `SharedPreferencesGazeSettingsStore` touches `SharedPreferences`. Migrate with `SharedPreferencesGazeSettingsStore(prefs)` (`readOnly: true` instead of `persistSettings: false`). Defaults are no longer written to the preferences on first read; only the migrated keyboard dwell is stored once.
- BREAKING: the per-setting providers (`duration`, `keyboardDuration`, `recoverTime`, `scrollFactor`, `fixationRadius`, `clickSoundVolume`, `clickSoundType`, `reselectionAcceleration`, `keyboardFontSize`, `keyboardIconSize`, `keyboardUtilityFontSize`, `keyboardUtilityIconSize`) are read-only `Provider`s that select from `settings`; there is no `.notifier.update` any more, use `ref.read(state.settings.notifier).edit((s) => s.copyWith(duration: 1500))`.
- BREAKING: the pointer settings `pointerColorPassive`, `pointerSize` and `pointerOpacity` (providers and notifiers) are replaced by `GazeSettings.pointerStyle` (provider `pointerStyleSetting`). The pointer view, `pointerColorProvider`, `pointerSizeProvider` and `pointerOpacityProvider` read it; the active and history pointer types now use the style color as well.
- BREAKING: `GazeInteractiveState.pointerStyle` and `pointerStyleListenable` are no longer nullable (the style of the settings, never "derived").
- The click sound reads `GazeInteractiveState.currentSettings` instead of providers; `dwellForGroup` / `dwellFor` need no `ref`.

### Fixed

- The in-app snap used stale element bounds after a transform moved elements without repainting them: a page that first painted while its route
  slid in (or an element inside a scale / slide animation behind a `RepaintBoundary`) kept the mid-animation rect, so the snap box landed on shifted
  positions until something repainted the element (e.g. a touch). `GazeInteractiveState.refreshBounds()` now re-measures the registered elements of
  the current route while any animation runs (throttled to 50 ms, driven by the gaze samples), once in the frame in which the last animation settled
  and once after a route change. `GazeBoundsReporter` now reports on every paint, so a cache that was cleared or overwritten from outside is refilled
  even when the element paints at the same rect.

### Removed

- BREAKING: `LocalStoreNotifier`, all `GazeInteractive...LocalNotifier` classes, `GazeInteractiveState.sharedPreferences`, `persistSettings`, `derivedPointerStyle()` and the pointer setting `pointerColorActive` (with the constant `gazeInteractiveDefaultPointerColorActive`): the active pointer type draws in the style color. The preference key `gazeInteractiveGazePointerColorActive` is ignored.
- BREAKING: `GazeElementData.snappable` (and `GazeSelectableData` / `GazeScrollableData` `snappable`) and every `snappable` parameter of the widgets and
  properties: `GazeButtonProperties`, `GazeTargetProperties`, `GazeTextFieldProperties`, `GazeView` and `GazeViewImpl`. They were unused since the legacy
  snap is gone; the in-app snap decides by visibility, route and `gazeInteractive`.
- BREAKING: `GazeButtonProperties.reselectableCount`, `GazeTargetProperties.reselectableCount` and the persisted `reselectionNumberOfLetterKeys` setting
  (`GazeInteractiveState.reselectionNumberOfLetterKeys`, `GazeInteractiveReselectionNumberOfLetterKeysNotifier` and the constants
  `gazeInteractiveDefault/Min/MaxReselectionNumberOfLetterKeys`) - the engine has no limit for a reselection series. The preference key
  `gazeInteractiveReselectionNumberOfLetterKeys` is dropped (an existing stored value is simply ignored). `reselectable` and the
  `reselectionAcceleration` setting stay.
- BREAKING: The per-button dwell fill animation of the former `GazeSelectionAnimation`: `GazeSelectionAnimationType` (`progress`, `rise`, `fade`) and the
  `type` property of `GazeSelectionAnimationProperties`, `GazeButtonProperties.gazeSelectionAnimationType`, `GazeButtonProperties.animationColor`,
  `GazeButtonProperties.recoverDuration`, and `GazeSelectionAnimationProperties.animationColor`, `.recoverMs`, `.color` and `.borderWidth` (the gaze
  border). The button no longer paints progress, gaze border or fade; the highlight box of the pointer view is the dwell feedback.
  `adaptiveForeground` stays and now applies to the static button color. `GazeButtonProperties.borderWidth` stays (static border width).
- BREAKING: The dwell logic of the former `GazeSelectionAnimation` (`onGazeEnter` / `onGazeLeave` of selectables, the reverse / recover animation); the `recoverTime`
  setting is now the recovery wait of the snap engine for repeats.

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
