# Architecture

`gaze_interactive` is organized in layers under `lib/src`. `lib/api.dart` is the only public entry point (explicit `show` lists, nothing under `lib/src` imports it).

## Layers and folders

| Folder | Responsibility |
| --- | --- |
| `core/` | Generic models and helpers: `GazeElementData`, `GazePointerStyle`, dwell group, constants, clock, platform and locale access, ref holder |
| `settings/` | `GazeSettings` (immutable value), `GazeSettingsStore` (+ SharedPreferences / in-memory), `GazeSettingsController`, `GazeSettingsNotifier` |
| `registry/` | `GazeElementRegistry` (registered elements, cached bounds), `GazeBoundsRefresher` (re-measures while something animates) |
| `routing/` | `GazeRouting`: current route, active flag, route filter |
| `hit_test/` | `GazeHitTester` (sweep for non-selectable elements), `GazeSweepGate` (movement gate) |
| `pointer/` | `GazePointerRegistry` (pointer views, who receives the gaze and draws the highlight, `hasGaze`, the pointer rect provider, the passive pointer builder), `GazeIdleTimer` |
| `snap/` | `GazeSnapEngine` (pure snap logic), `GazeInAppSnap` (runtime and its switches: `active`, `repeat`, `freeRingStyle`), `GazeSnapTargetBuilder`, `GazeSnapViewState`, resolver, geometry, visibility check |
| `diagnostics/` | Rate-limited element errors, "no element reachable" episodes, diagnostic sink |
| `services/` | `GazeSpeechInput` / `GazeSoundPlayer` interfaces with the plugin adapters, click sound provider |
| `theme/` | `GazeTheme` (`ThemeExtension`): colors of the library widgets |
| `l10n/` | `GazeStrings` (English defaults) and `GazeStringsScope`: every user-visible text |
| `widgets/` | `GazeButton`, `GazeTarget`, `GazeSlider`, `GazeScrollable` (+ `GazeScrollSemantics`, its runtime scroll-semantics switch), `GazeView`, toggles, text field, date picker, pointer view, snap visuals |
| `keyboard/` | Self-contained keyboard layer: `GazeKeyboard.show`, `layouts/`, `keys/`, `sizes/`, `text/`, `utility_buttons/`, `speech/`, `hardware_keys/`, `page/` |
| `gaze_interactive_state.dart` | `GazeInteractiveState`: thin facade for hosts and widgets that composes the parts above; it owns no snap, pointer or settings state of its own (`state.snap`, `state.pointers` give the library widgets the parts) |
| `gaze_interactive_provider.dart`, `gaze_context.dart` | `gazeInteractiveProvider` and `GazeContext` (provides the state to the widget tree) |

## Data flow of a gaze sample

```
tracker / mouse
   |  GazeInteractiveState.onGaze(position)
   v
GazePointerRegistry.current (the library GazePointerView, or a custom pointer view)
   |  onGaze -> onPointerMove(position, size)
   v
GazeInAppSnap.onGaze                         GazeHitTester.onPointerMove
   |  GazeSnapTargetBuilder: selectables       |  GazeSweepGate, then sweep: elements of the
   |  of the current route under the gaze      |  current route overlapping the pointer
   |  and really on screen                     v
   v                                         onGazeEnter / onGazeLeave (GazeView, scrollables)
GazeSnapEngine.update  -> GazeSnapUpdate
   |  held target, dwell progress, fire
   v
GazeSnapViewState (drawn by GazePointerView)      fire: element.onActivate -> click sound + onTap
```

1. `onGaze` ignores samples while the state is inactive, touches the idle timer and hands the position to the current pointer view.
2. The pointer view reports its position through `onPointerMove`. If no pointer view did (none mounted, or a custom one), `onGaze` feeds the snap runtime with the raw gaze, so a selectable is never left without its snap.
3. `GazeInAppSnap` asks the `GazeSnapTargetBuilder` for the targets of this sample (selectables of the current route, containing the gaze or within the exit radius of the held one, painted and visible) and runs the pure `GazeSnapEngine`.
4. The engine holds one target with hysteresis, runs its dwell and reports `fireReady`. The runtime activates the element in a microtask (`onActivate`: click sound, then `onTap`) and publishes a `GazeSnapViewState` that the pointer view draws as ring or highlight box.
5. Elements that are not snap selectables (`GazeView`, scrollables) are found by `GazeHitTester`; it never enters selectables.
6. No gaze for 100 ms: `GazeIdleTimer` drops the held target. A route change or `active == false` resets the engine.

## Dwell resolution

The dwell time of a target is resolved when the snap target is built:

1. the element's own override (`GazeElementData.dwellMs`, set by `dwellMs` / `animationDuration` of the widgets), else
2. the setting of the element's `GazeDwellGroup`: `GazeSettings.keyboardDuration` for the keyboard group, `GazeSettings.duration` otherwise.

`GazeSettings.dwellMsFor` implements it. For a reselectable target that fired before, the engine multiplies the dwell with `reselectionAcceleration` (floored at `GazeSnapConfig.minDwellMs`); a non-reselectable one fires again only if `snapRepeat` is on, after `recoverTime`.

## Settings flow

`GazeSettingsStore.load()` -> `GazeSettingsController` (holds the current `GazeSettings`, internal) -> `GazeSettingsNotifier` (the `state.settings` provider, follows the controller) -> per-setting providers (`state.duration`, ... select one field). Settings are read through these providers only (`ref.watch(state.settings)`, `ref.read(state.duration)`); the facade has no second getter or listenable. Changes go the other way: `notifier.edit((s) => s.copyWith(...))` -> controller `update` -> `GazeSettingsStore.save()`. `persist: false` changes only the in-memory value. `GazeSharedPreferencesSettingsStore` is the only code that touches shared_preferences.

## Layer rules

- Nothing under `lib/src` imports `lib/api.dart`.
- `lib/api.dart` exports only what hosts use or extend (widgets, state, settings, services interfaces, snap engine and visuals for custom overlays); implementation details stay in `lib/src` and are imported there by the library tests (`test/architecture/layer_rules_test.dart` checks the export list).
- `keyboard/` depends only on `core`, `widgets`, `services`, `settings`, `theme` and `l10n` (plus the state and provider files); nothing outside `keyboard/` imports it.
- Dependencies point down only (`test/architecture/layer_rules_test.dart`): `core/` and `l10n/` import nothing from other layers; `theme/`, `settings/`, `registry/`, `routing/`, `diagnostics/` and `pointer/` import only `core/`; `hit_test/` adds `diagnostics/`, `registry/`, `routing/`; `snap/` adds `settings/` (never `widgets/`); `services/` import only `core/` (the click sound provider also reads the root provider); `widgets/` import `core/`, `l10n/`, `snap/`, `theme/` and the root state and provider files.
- No host-specific look, text or data: colors come from `GazeTheme`, texts from `GazeStrings`, plugins sit behind `GazeSpeechInput` / `GazeSoundPlayer`; no `dart:io`.

`test/architecture/layer_rules_test.dart` reads the import and export directives of every file under `lib/src` and fails with the offending `file -> import` pairs. It runs with `flutter test`. The lint `public_member_api_docs` (see `analysis_options.yaml`) keeps the public API documented.
