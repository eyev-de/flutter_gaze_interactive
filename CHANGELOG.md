# Changelog

All notable changes to this package are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this package adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `GazeSlider` (`lib/src/widgets/slider/`): a slider with discrete steps, every step a round snap target (`GazeButton`, circle or pill). Takes `values` (or `GazeSlider.range(min, max, step)`), the current `value` (the nearest step is selected, so a value outside the range clamps to the first / last step), `onChanged`, `enabled`, a `stepBuilder` for the icon or label inside a step (`GazeSliderStep`: value, index, isSelected, isReached), `axis` (horizontal, or vertical with the first step at the bottom) and `GazeSliderSizes` (step size and width factor, label and icon sizes). Colors come from `GazeTheme` (accent for the track and reached steps, `onSurface` for the selected step, `surface` behind the outlined steps).
- Theming and texts: `GazeTheme` (a `ThemeExtension` with accent, surface, destructive, disabled and scroll indicator colors; `GazeTheme.of(context)` and `GazeTheme.fromColorScheme`), `GazeStrings` (English defaults for the utility button labels, enter key, delete dialog, date picker weekdays / buttons and the macOS debug microphone dialog) and `GazeStringsScope` (provides translated strings below the app's `Localizations`), `GazeKeyboardState.mailCompletions` / `defaultMailCompletions`, `Language.fromLocale` / `Language.system`.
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
- Clean architecture: `GazeInteractiveState` (now `lib/src/gaze_interactive_state.dart`, provider `lib/src/gaze_interactive_provider.dart`) is a thin facade over single-purpose classes: `GazeElementRegistry` and `GazeBoundsRefresher` (`registry/`), `GazeHitTester` and `GazeSweepGate` (`hit_test/`), `GazePointerRegistry` and `GazeIdleTimer` (`pointer/`), `GazeRouting` (`routing/`), the snap runtime split into `GazeInAppSnap`, `GazeSnapTargetBuilder`, `GazeSnapViewState` and the visibility check (`snap/`), the rate-limited error and reachability diagnostics (`diagnostics/`) and the services (`services/`). The public API of the facade stays the same except for the items under "Changed" and "Removed".
- Services behind interfaces: `GazeSpeechInput` (dictation of the keyboard microphone button: `initialize`, `locales`, `hasPermission`, `isListening`, `listen` as a text stream, `stop`; default `SpeechToTextGazeSpeechInput`) with `GazeSpeechLocale`, and `GazeSoundPlayer` (`playClick`; default `AudioplayersGazeSoundPlayer`, now instance based). `GazeInteractiveState({speechInput, soundPlayer})` takes them optionally; both defaults touch their plugin only on first use.
- `GazeInteractiveState.playClickSound({defaultVolume})`, `isGazeInteractive(element)` and `GazeSettings.dwellMsFor(group, {overrideMs})`.
- Unit tests for `GazeElementRegistry`, `GazeHitTester`, `GazeSweepGate`, `GazePointerRegistry` and the services.

### Changed

- BREAKING: the keyboard is a self-contained layer `lib/src/keyboard/` (moved from `lib/src/widgets/keyboard/`; subfolders `layouts/`, `keys/`, `sizes/`, `text/`, `utility_buttons/`, `speech/`, `hardware_keys/`, `page/`). It depends on core, widgets, services, settings, theme and l10n only; nothing outside it imports it (enforced by `test/architecture/layer_rules_test.dart`), so it can become its own package later. The public names stay exported from `api.dart`, except as listed below.
- BREAKING: `GazeKeyboard` is no longer a singleton: use the static `GazeKeyboard.show(context, state, before, onBack, onDismissed)` and `GazeKeyboard.isShown` instead of `GazeKeyboard().show(...)` / `GazeKeyboard().isShown`. The scroll controller and focus node of the dialog now belong to its page widget and are disposed with it (the public `GazeKeyboard().node` is gone).
- BREAKING: the keyboard size providers moved off `GazeInteractiveState`. Configured sizes (`state.keyboardFontSize`, `keyboardIconSize`, `keyboardUtilityFontSize`, `keyboardUtilityIconSize`) are now `gazeKeyboardFontSizeProvider`, `gazeKeyboardIconSizeProvider`, `gazeKeyboardUtilityFontSizeProvider` and `gazeKeyboardUtilityIconSizeProvider`; the computed sizes (`state.keyboardComputedFontSize`, ...) are `gazeKeyboardComputedFontSizeProvider`, `gazeKeyboardComputedIconSizeProvider`, `gazeKeyboardComputedUtilityFontSizeProvider` and `gazeKeyboardComputedUtilityIconSizeProvider`; their notifier has `publish(size)` (deferred to after the frame, deduplicated per value) instead of the static caches of the keys and buttons. The persisted values stay in `GazeSettings` (`keyboardFontSize`, ..., `keyboardDuration`), `GazeDwellGroup.keyboard` and `reselectionAcceleration` stay in the core: they are generic dwell concepts and host-visible settings.
- BREAKING: the keyboard size constants `gazeInteractiveDefault/Min/MaxKeyboardFontSize`, `...KeyboardIconSize`, `...KeyboardUtilityFontSize` and `...KeyboardUtilityIconSize` moved to `lib/src/keyboard/sizes/` (still exported from `api.dart`); `gazeInteractiveKeyboardSizeAuto` stays in `core/constants.dart` as part of the `GazeSettings` contract (0 = auto).
- BREAKING: `TextEditingControllerExtension` left `core/extensions.dart` (the core extensions are generic again) and is split into three keyboard extensions exported from `api.dart`: `TextEditingControllerExtension` (`insert` with the `KeyboardType`, `backspace`, `deleteForward`, `paste`, `cut`, `copy`), `GazeTextCursor` (`moveCursorLeft`, `moveCursorRight`, `moveCursorMostRight`) and `GazeTextGraphemes` (`graphemeBefore`, `graphemeAfter`). `TextEditingControllerTextNotifier` and the clipboard provider moved from `core/` to `keyboard/text/`.
- `Keyboards.germanDesktop` / `germanMobile` / `englishDesktop` / `englishMobile` / `germanSpeak` / `englishSpeak` (test-only) are now the top-level functions `germanDesktopLayout`, ... in `keyboard/layouts/`, one file per layout; `Language`, `KeyboardPlatformType` and `KeyboardType` have their own files; `GazeKey.validCharacters` is gone; the keyboard hardware key helpers (`gazeHardwareKeyActionFor`, ...) are split over `keyboard/hardware_keys/` and no longer exported from one file.
- BREAKING: no Skyle look, text or data in the library. `tealColor`, `surfaceColor`, `deleteButtonColor`, `deleteButtonTextColor`, `textDisabledColor` and `disabledBaseButtonColor` are removed (no longer exported from `api.dart`); the colors of the keyboard, utility buttons, delete dialog, date picker, keyboard text field and scroll indicators come from `GazeTheme.of(context)`. Migrate by registering a `GazeTheme` in `ThemeData.extensions` (`accent` = old `tealColor`, `onAccent` and `surface` = old `surfaceColor`, `destructive` = old `deleteButtonColor`); without it neutral colors derived from the `ColorScheme` are used.
- BREAKING: every user-visible text comes from `GazeStrings`. The `label` of the keyboard utility buttons (`CopyButton`, `CutButton`, `PasteButton`, `SelectButton`, `UndoButton`, `RedoButton`, `DeleteButton`, `DeleteWordButton`, `DeleteAllButton`, `MoveCursor*Button`, `MicrophoneButton`) and the dialog texts of `DeleteAllButton` and the `cancelLabel` / `selectLabel` of `GazeDatePicker` are nullable now: `null` (the default) uses the `GazeStrings` of the context (an empty label still means icon only). The date picker header says `WED` instead of `WEN`. `GazeKeyboard.show` takes its semantic label from `GazeStrings.keyboard`.
- BREAKING: `GazeKeyboardState` no longer picks mail completions itself: the old `MailCompletions` and the `@eyev.de` debug entry are gone, pass `mailCompletions` (default `GazeKeyboardState.defaultMailCompletions`, a neutral list).
- BREAKING: `GazeKeyboardState.language` defaults to `Language.system` (German for German system locales, English otherwise) instead of German.
- BREAKING: `GazeKey` takes `Color? color` (null = the faded `GazeTheme.accent`) and `accent` (full `GazeTheme.accent`); `GazeScrollableIndicatorState.iconColor` is a method taking the `GazeTheme`; `GazeKeyboardTextWidget.textStyle` has no fixed color (it uses `GazeTheme.onSurface` unless it sets one); `GazeKeyboardUtilityBaseButton` and `MicrophoneButton.disabledColor` resolve their colors from the theme.
- No `dart:io` in the library: platform checks use `defaultTargetPlatform` (works on the web and in tests) and the default dictation locale / `GazeSpeechLocale.equalsSystemLocale` use `PlatformDispatcher.instance.locale`. `KeyboardPlatformType` and the modifier keys follow `defaultTargetPlatform` unless the host passes a `selectedKeyboardPlatformType`.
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

- BREAKING: the hit-test sweep never enters selectables any more (also not while `snapActive` is off): the snap runtime, or an external driver through `GazeElementData.onActivate`, owns them. The sweep enters every other element that belongs to the current route and overlaps the inner area of the pointer (`GazePointerUtil.computeFactor`); this is the check the Skyle predicate used. Without a `routeFilter` an element belongs to the current route when its route is null or equal to it.
- BREAKING: the speech-to-text providers moved to `lib/src/keyboard/speech/` and run on `GazeInteractiveState.speechInput`: `keyboardSpeechToTextProvider` holds a `GazeSpeechInput` (was `SpeechToText`; its `init()` is gone, `hasPermission` is a method), `keyboardSpeechToTextLocalesProvider` yields `List<GazeSpeechLocale>` (was `List<LocaleName>`; `systemLocaleName` is now `systemLocale`).
- BREAKING: `GazeInteractiveState` no longer sets `AudioCache.instance.prefix` in its constructor. The click sound player sets it when it plays its first click; a host whose own audioplayers sources rely on the empty prefix sets it itself.
- BREAKING: `lib/api.dart` uses explicit `show` lists everywhere. Hidden internals: `GazeShape`, `GazePointerUtil`, the pointer view providers (`pointerSizeProvider`, ...), the keyboard color constants, `KeyboardTextFieldStatus` and the speech status / listening providers. `gazePointerAlwaysVisibleProvider` and `gazePointerHistoryNumberProvider` stay exported. Nothing under `lib/src` imports `api.dart` any more.
- `GazeView` and the text field keep a stable `GlobalKey` in their `State` instead of creating one in `build`.

### Fixed

- The in-app snap used stale element bounds after a transform moved elements without repainting them: a page that first painted while its route
  slid in (or an element inside a scale / slide animation behind a `RepaintBoundary`) kept the mid-animation rect, so the snap box landed on shifted
  positions until something repainted the element (e.g. a touch). `GazeInteractiveState.refreshBounds()` now re-measures the registered elements of
  the current route while any animation runs (throttled to 50 ms, driven by the gaze samples), once in the frame in which the last animation settled
  and once after a route change. `GazeBoundsReporter` now reports on every paint, so a cache that was cleared or overwritten from outside is refilled
  even when the element paints at the same rect.

### Removed

- BREAKING: `GazeInteractiveState.predicate` and `PredicateReturnState`: nothing needs a custom hit decision any more (the selectables are driven by the snap engine). Use `routeFilter` for the route logic.
- BREAKING: the active pointer type: `GazePointerType.active`, `GazePointerState.action` / `onAction`, `GazePointerAction`, `GazeInteractiveState.onFixation`, `GazePointerData.onFixation` / `onIdle` and the fixation animation providers. `GazePointerType` keeps `passive` and `history` (used by the Skyle validation page).
- BREAKING: `GazeButtonProperties.gazeHitBorderRadius` and `GazeTargetProperties.gazeHitBorderRadius`: they only shaped the hit area of the sweep for selectables while the snap was off; the snap resolves targets by their rectangle (`gazeHitInsets` stays).
- BREAKING: `GazeElementData.onScroll` and the `onGazeEnter` / `onGazeLeave` parameters of `GazeSelectableData`.
- BREAKING: `maybePlayButtonClickSound` (use `GazeInteractiveState.playClickSound`; the provider `buttonMaybePlaySoundProvider` stays), the static `SoundPlayerUtil` (now `AudioplayersGazeSoundPlayer`), `GazePoint`, `Responsive`, `GazeInteractiveState.reportElementError` / `gazeHitRect` and the unused constants `gazeInteractiveMin/MaxPointerOpacity`, `gazeInteractiveMin/MaxFixationRadius` and `gazeInteractiveReselectionMin/MaxAcceleration`.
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
