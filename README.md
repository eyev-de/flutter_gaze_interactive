# Gaze Interactive

A Flutter UI component library purpose-built for eye tracking. It provides a complete set of interface elements - buttons, text fields, keyboards, scroll views, and more - that people can operate entirely with their eyes using a remote eye tracker like [Skyle](https://eyev.de).

## How It Works

Eye trackers send a stream of gaze coordinates - where on screen the user is looking. This library takes those coordinates and turns them into meaningful interactions: selecting buttons, typing text, scrolling through content, and navigating between screens.

The core challenge is that eye gaze is inherently imprecise compared to a finger tap or mouse click. Eyes jitter, trackers have noise, and "looking at something" is a fuzzy concept. Every design decision in this library addresses that reality.

### The Gaze Pointer

A visible ring follows the user's gaze on screen. This gives the user direct feedback about where the system thinks they're looking - essential because, unlike a mouse cursor, you can't feel where your eyes are pointing.

The pointer view (`GazePointerView`) is added once as an overlay above the app. While the in-app snap is on (the default, `GazeInteractiveState.snapActive`), it draws the **snap ring and highlight box** (see "Snap to Item" below). The pointer type of `GazePointerState` only applies to the plain pointer that is drawn while the snap is off (for hosts whose gaze is snapped by an external driver):
- **Passive**: A static circle that follows the gaze position.
- **History**: Leaves a fading trail of past positions, helpful for calibration and debugging.

The look of the ring and the box is a `GazePointerStyle` (size, color, border width, opacity, optional center dot). It is `GazeSettings.pointerStyle`; a host can also set it in memory only with `GazeInteractiveState.pointerStyle`.

### Snap to Item

Since you can't "click" with your eyes, this library uses **dwell time** - looking at an element long enough triggers selection. The interaction is **snap to item**:

- **Targets are the registered elements.** Every gaze selectable (`GazeButton`, keyboard keys, toggle buttons, text field, switch, radio button, date picker) registers itself as a snap target through `GazeTarget` with its bounds, route, dwell time and corner radius. Only targets of the current route that are really on screen (painted, `TickerMode` enabled, not in an `Offstage` subtree or below an opaque route) are considered.
- **The pointer snaps onto the target under the gaze.** The `GazeSnapEngine` resolves the gaze onto one target, holds it with a little stickiness (an exit radius and a few confirming samples before another target steals it), so tracker jitter does not make the highlight jump.
- **The highlight box is the dwell feedback.** `GazePointerView` morphs the pointer ring into a highlight box that follows the shape of the element, and the box contracts onto it while the user keeps looking. The element itself paints nothing but its static background. When the dwell completes, the element is activated (click sound and `onTap`). If the user looks away before that, nothing happens and the dwell starts over on the next element.
- **Dwell time per element or group.** An element has a dwell override (`dwellMs`, `GazeButtonProperties.animationDuration`) or belongs to a `GazeDwellGroup` (`standard`, `keyboard`) with its own persisted setting (`GazeInteractiveState.duration`, `keyboardDuration`). `GazeInteractiveState.dwellFor` resolves it.
- **Repeats.** Elements marked `reselectable` (keyboard keys, cursor and delete buttons) fire again and again while the gaze stays on them, each time after a shorter dwell (**reselection acceleration**). `GazeInteractiveState.snapRepeat` makes every other target repeat after the recovery time (`recoverTime`), too.

Hosts whose gaze is snapped by an external driver (for example an OS-level overlay that snaps onto targets of another window) switch the in-app snap off with `GazeInteractiveState.snapActive = false`; the pointer is then the plain pointer of `GazePointerState` again and the selectables are activated by the host through `GazeElementData.onActivate`. Such a host can reuse the pure `GazeSnapEngine` (with `GazeSnapConfig`, `GazeSnapTarget` and a `GazeSnapResolver`) on its own target list: it has no timers, clocks or platform code, the caller passes the time and the targets with every gaze sample and acts on the `GazeSnapUpdate`.

### Snap to Item

Since you can't "click" with your eyes, this library uses **dwell time** - looking at an element long enough triggers selection. The interaction is **snap to item**: the pointer ring morphs into a highlight box on the element under the gaze and stays on it (with a little stickiness, so tracker jitter does not make it jump). While the user keeps looking, the box contracts onto the element; when it lands, the element is activated. If they look away before that, nothing happens and the dwell starts over on the next element.

The dwell time is per element group (standard, keyboard) and can be overridden per element. The look of the ring and the box is a `GazePointerStyle` (`GazeSettings.pointerStyle`, in memory `GazeInteractiveState.pointerStyle`). Hosts whose gaze is snapped by an external driver switch the in-app snap off with `GazeInteractiveState.snapActive = false`; the pointer is then the plain passive circle again.

**Reselection acceleration** makes repeated selections faster. For example, when typing on the keyboard, each consecutive letter selection requires slightly less dwell time than the last. This dramatically improves typing speed for experienced users.

### Routes

In any app with multiple screens, you don't want gaze accidentally activating buttons on a screen that's hidden behind a dialog or another page. Every interactive element registers with a **route** identifier (a simple string like `"home"` or `"settings"`). The system only considers elements whose route matches the currently active route. When the route changes - say, a keyboard dialog opens on top of the main screen - elements on the main screen become inert until the user navigates back.

On top of the route, the snap only considers elements that are really on screen (see "Snap to Item"), so an `Offstage` subtree or a hidden `IndexedStack` child is never selected.

## Components

### Button

A button that the gaze snaps onto. The user looks at it, the highlight box lands on it, and the action triggers on completion of the dwell. Supports border radius, icons, text labels, an optional gaze hit area larger than the visual (`gazeHitInsets`), a dwell time override, and sound feedback.

### Slider

A slider with discrete steps (`GazeSlider`): every step is a round snap target, the selected step is drawn larger and the track fills up to it. Steps can hold an icon or a label; the colors come from `GazeTheme`.

### Keyboard

A full on-screen keyboard designed for eye gaze input. It opens as an overlay when a text field receives focus.

Key design choices for gaze usability:
- **Large key targets** with generous spacing to reduce mis-selections.
- **Reselectable keys** with acceleration - the gaze can stay on a key to repeat it, each repeat after a shorter dwell.
- **Own dwell time**: the keys and utility buttons use the keyboard dwell time (`GazeInteractiveState.keyboardDuration`), independent of the dwell time of the other elements.
- **Utility buttons** for common text operations: delete word, move cursor, select, copy, cut, paste, undo, redo.
- **Multiple layouts** supporting different languages (e.g., German, English) and modes (standard, email, symbols).
- **Speech-to-text** as an alternative input method for longer text.

Host data of the keyboard: `GazeKeyboardState.language` (default: the system language, English unless German), `keyboardPlatformType` (default: derived from `defaultTargetPlatform`) and `mailCompletions` (the completions of the email keyboard, default `GazeKeyboardState.defaultMailCompletions`).

### Look and Texts

The library has no look or language of its own. The colors come from the `GazeTheme` theme extension (`ThemeData.extensions`); without it neutral colors are derived from the ambient `ColorScheme`. The user-visible texts come from `GazeStrings` (English defaults), provided with a `GazeStringsScope` below the app's `Localizations`:

```dart
MaterialApp(
  theme: ThemeData(extensions: [GazeTheme.fromColorScheme(scheme).copyWith(accent: myAccent, onAccent: myOnAccent)]),
  builder: (context, child) => GazeStringsScope(strings: GazeStrings(copy: l10n.copy, weekdays: [...]), child: child!),
);
```

### Text Field

A text input field that integrates with the gaze keyboard. When the user selects it, the keyboard opens automatically.

### Scroll View

Scrolling by gaze works through edge detection. The scroll area is divided into zones - looking at the top zone scrolls up, looking at the bottom scrolls down. The further toward the edge the user looks, the faster the scroll. Visual indicators (arrows) appear at the top and bottom to show when scrolling is possible and in which direction.

### Switch Button

A toggle switch operable by gaze. Look at it to flip between on and off states.

### Radio Button and Toggle Buttons

Selection controls for choosing between options, each fully operable through gaze dwell time.

### Date Picker

A calendar-style date picker with large, gaze-friendly touch targets.

### Gaze Pointer View

The pointer visualization itself, added as an overlay to the app. It draws the snap ring and highlight box (see "Snap to Item"); size, color and opacity come from `GazeSettings.pointerStyle`, the pointer type applies while the snap is off.

## Sound Feedback

Auditory feedback is important for gaze interaction because the user's eyes are already occupied with looking at targets - they can't simultaneously watch for visual confirmation elsewhere. A click sound plays on each successful selection (configurable between typewriter and keyboard sounds, with adjustable volume or mute). The sound is played through a `GazeSoundPlayer`; the default `AudioplayersGazeSoundPlayer` uses the audioplayers plugin, a host can pass its own to `GazeInteractiveState(soundPlayer: ...)`.

## Architecture

```
GazeContext                        <- Wraps the entire app, provides gaze state
  |
  +-- GazeInteractiveState         <- Thin facade for hosts and widgets, composes:
  |     |
  |     +-- GazeElementRegistry    <- registry/: registered elements and their cached bounds (+ GazeBoundsRefresher)
  |     +-- GazeHitTester          <- hit_test/: enters / leaves the non-selectables the pointer overlaps
  |     +-- GazePointerRegistry    <- pointer/: pointer views, which one gets the gaze and draws the highlight (+ GazeIdleTimer)
  |     +-- GazeRouting            <- routing/: current route, active flag, route filter
  |     +-- GazeInAppSnap          <- snap/: GazeSnapEngine over the selectables of the current route
  |     +-- GazeSettingsController <- settings/: dwell times, pointer, sounds, scroll speed, etc.
  |     +-- diagnostics/           <- rate-limited element errors, "no element reachable" episodes
  |     +-- GazeSpeechInput        <- services/: dictation of the keyboard microphone button
  |     +-- GazeSoundPlayer        <- services/: click sound
  |
  +-- GazePointerView              <- Draws the snap ring and highlight box
  |     |
  |     +-- Receives gaze data from eye tracker
  |     +-- Feeds the snap runtime and the hit tester
  |
  +-- Interactive Widgets           <- Buttons, keyboard keys, switches, etc.
        |
        +-- GazeTarget              <- Registers each selectable as a snap target, paints its static background
        +-- Register/unregister with GazeInteractiveState on lifecycle
        +-- Activated through onActivate once its dwell completed
```

The eye tracker feeds gaze coordinates into `GazeInteractiveState`. On every update, the snap engine resolves the gaze onto one of the registered selectables of the current route, holds it and runs its dwell; the pointer view draws the highlight box. Other registered elements (scrollables, `GazeView`) are found by a hit-test sweep: an element of the current route is looked at when it overlaps the inner area of the pointer (30% to 60% of its size); it receives `onGazeEnter` / `onGazeLeave`. Which elements belong to the current route is decided by `GazeInteractiveState.routeFilter` (default: the element's route equals the current route or is null).

The dictation of the keyboard goes through a `GazeSpeechInput` (default `SpeechToTextGazeSpeechInput`, speech_to_text plugin). Both default adapters touch their plugin only when first used, so creating the state has no global side effect.

All settings - dwell time duration, pointer style, sound volume, scroll speed - are one immutable `GazeSettings` value that a `GazeSettingsStore` loads and saves (`SharedPreferencesGazeSettingsStore` keeps them on the device, `InMemoryGazeSettingsStore` for tests).

## Getting Started

Wrap your app with `GazeContext`, then use the provided widgets (`GazeButton`, `GazeTextField`, `GazeScrollable`, etc.) in place of standard Flutter widgets. Set `state.currentRoute` when navigating between screens. Add a `GazePointerView` overlay above the app: it draws the snap highlight and feeds the gaze to the snap runtime.

Feed gaze data from your eye tracker by calling `state.onGaze(Offset)` with screen coordinates.

## Usage Examples

### Setup

```dart
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final state = GazeInteractiveState(settingsStore: SharedPreferencesGazeSettingsStore(prefs));
  runApp(GazeContext(state: state, child: const MyApp()));
}
```

### GazeButton

```dart
GazeButton(
  color: Colors.blue,
  properties: GazeButtonProperties(
    text: const Text('Tap me'),
    route: '/',
  ),
  onTap: () => print('tapped'),
)
```

### GazeTextField with Keyboard

```dart
GazeTextField(
  route: '/',
  focusNode: focusNode,
  controller: controller,
  onChanged: (value) {},
  properties: GazeTextFieldProperties(
    style: const TextStyle(fontSize: 20),
    inputDecoration: const InputDecoration(hintText: 'Search'),
  ),
  onFocus: () {
    GazeKeyboard.show(
      context,
      GazeKeyboardState(
        node: focusNode,
        route: '/dialog',
        placeholder: 'Search',
        language: Language.english,
        type: KeyboardType.extended,
        controller: controller,
      ),
      () => state.currentRoute = '/dialog',
      (ctx) => Navigator.of(ctx).pop(),
      (ctx) => state.currentRoute = '/',
    );
  },
)
```

### GazeSwitchButton

```dart
GazeSwitchButton(
  route: '/',
  value: true,
  onChanged: (value) {},
  properties: GazeSwitchButtonProperties(gazeInteractive: true),
)
```

### GazeScrollable

```dart
GazeScrollable(
  route: '/',
  child: ListView(
    children: [...],
  ),
)
```

### GazePointerView and pointer style

```dart
// Overlay above the app: draws the snap ring and highlight box.
GazePointerView(
  state: GazePointerState(type: GazePointerType.passive),
)

// Optional: a custom look of the ring and the box (in memory only; edit the settings to persist it).
state.pointerStyle = const GazePointerStyle(colorArgb: 0xFF00BCD4, size: 60, borderWidth: 4, centerDot: true);
```

### Dwell time

```dart
// Persisted dwell time of the standard elements and of the keyboard keys, in ms.
ref.read(state.settings.notifier).edit((s) => s.copyWith(duration: 1500, keyboardDuration: 1200));
final dwell = ref.watch(state.duration); // derived provider of one setting

// Per element override.
GazeButtonProperties(route: '/', animationDuration: 800)
```

## Requirements

- Flutter >= 3.38.0
- Dart SDK >= 3.8.0

Uses [Riverpod](https://riverpod.dev/) for state management. For Linux audio support, see [audioplayers Linux requirements](https://github.com/bluefireteam/audioplayers/blob/main/packages/audioplayers_linux/requirements.md).
