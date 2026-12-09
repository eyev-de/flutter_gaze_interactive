# Gaze Interactive

A Flutter UI library for gaze control with **any eye tracker**. It turns a stream of gaze coordinates into interaction: buttons, toggles, a slider, text input with an on-screen keyboard, gaze scrolling and a date picker, all operable with the eyes alone. The library knows nothing about a specific tracker: you feed it screen positions (`GazeInteractiveState.onGaze`), a mouse or touch input works just as well for development.

Eye gaze is imprecise: eyes jitter and trackers are noisy. Every design decision of the library addresses that.

## Interaction model: snap to item

Looking at something is not clicking it, so the library uses **dwell time** together with **snap to item**:

- Every gaze selectable (`GazeButton`, keyboard keys, toggle buttons, switch, radio, slider steps, text field, date picker) registers itself as a **snap target** with its bounds, route, dwell time and corner radius.
- The pointer ring **snaps onto the target under the gaze** and holds it with a little stickiness, so jitter does not make the highlight jump. Only targets of the current route that are really on screen are considered.
- The **highlight box is the dwell feedback**: it takes the shape of the element and contracts onto it while the user keeps looking. When it lands, the element is activated (click sound and `onTap`). Looking away before that cancels the dwell.
- **Dwell time** comes from the element's own override (`dwellMs`) or from its group (`GazeDwellGroup.standard` / `keyboard`), both persisted settings.
- **Reselectable** elements (keyboard keys, cursor and delete buttons) repeat while the gaze stays on them, each time after a shorter dwell (reselection acceleration).
- **Routes**: every element has a route string. Only elements of `GazeInteractiveState.currentRoute` react, so a screen below a dialog stays inert.

## Quick start

```dart
import 'package:gaze_interactive/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final state = GazeInteractiveState(settingsStore: GazeSharedPreferencesSettingsStore(prefs));

  // Your eye tracker (or a mouse listener): screen coordinates in logical pixels.
  tracker.gazeStream.listen((point) => state.onGaze(Offset(point.x, point.y)));

  runApp(GazeContext(state: state, child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: const HomePage(),
    // One pointer view above the Navigator: it draws the snap ring and highlight box and feeds the snap runtime.
    builder: (context, child) => Stack(children: [child!, GazePointerView()]),
  );
}
```

Use the gaze widgets instead of the standard ones and keep `state.currentRoute` in sync with the visible screen:

```dart
GazeButton(
  color: Colors.blue,
  onTap: () => debugPrint('tapped'),
  properties: GazeButtonProperties(route: '/', text: const Text('Tap me')),
)
```

The `example/` app shows every component, the settings and optional gaze input from a Skyle tracker; with mouse or touch it needs no tracker.

## Components

| Widget | Purpose |
| --- | --- |
| `GazeButton` | Button with text, icon, hit insets, dwell override |
| `GazeTarget` | Registers any child as a snap target, paints its static background |
| `GazeTextField` | Text field that opens the gaze keyboard on focus |
| `GazeSwitchButton`, `GazeToggleButtons`, `GazeRadioButton` | Toggles and selection controls |
| `GazeSlider` | Discrete steps, each a round snap target (`GazeSlider.range` for numbers) |
| `GazeScrollable` | Scrolling by looking at the top or bottom zone, with arrow indicators |
| `GazeView` | Base for custom elements that react to `onGazeEnter` / `onGazeLeave` |
| `GazeDatePicker` | Calendar with large targets |
| `GazeKeyboard` | Full-screen keyboard dialog (`GazeKeyboard.show`) with utility buttons (copy, paste, undo, ...), several layouts and speech-to-text |
| `GazePointerView` | Pointer overlay: snap ring and highlight box (type `passive` or `history` while the snap is off) |

```dart
GazeKeyboard.show(
  context,
  GazeKeyboardState(node: focusNode, route: '/keyboard', controller: controller, type: GazeKeyboardType.extended),
  () => state.currentRoute = '/keyboard', // before it opens
  (ctx) => Navigator.of(ctx).pop(), // submit / close keys
  (ctx) => state.currentRoute = '/', // after it closed
);
```

## Settings

All user settings (dwell times, recover time, scroll factor, click sound, reselection acceleration, keyboard sizes, pointer style) are one immutable `GazeSettings`. A `GazeSettingsStore` loads and saves it: `GazeSharedPreferencesSettingsStore` keeps it on the device (`readOnly: true` for secondary engines), `GazeInMemorySettingsStore` is for tests and examples.

```dart
// Change and persist.
ref.read(state.settings.notifier).edit((s) => s.copyWith(duration: 1500, keyboardDuration: 1200));
// Watch one setting (the providers are the one way to read settings).
final dwell = ref.watch(state.duration);
// Change without a ref, in memory only (e.g. a style that the host stores elsewhere).
await state.editSettings((s) => s.copyWith(pointerStyle: style), persist: false);
// Per element override.
GazeButtonProperties(route: '/', animationDuration: 800)
```

The keyboard sizes are read through `gazeKeyboardFontSizeProvider` and its siblings; 0 means auto.

## Theming and strings

The library has no look or language of its own. Colors come from the `GazeTheme` theme extension; without it neutral colors are derived from the `ColorScheme`. Texts come from `GazeStrings` (English defaults), provided with a `GazeStringsScope` below the app's `Localizations`.

```dart
MaterialApp(
  theme: ThemeData(extensions: [GazeTheme.fromColorScheme(scheme).copyWith(accent: myAccent)]),
  builder: (context, child) => GazeStringsScope(strings: GazeStrings(copy: l10n.copy), child: child!),
);
```

## Speech and sound

Dictation of the keyboard microphone button runs behind `GazeSpeechInput` (default: a speech_to_text adapter), the click sound behind `GazeSoundPlayer` (default: an audioplayers adapter). Pass your own to `GazeInteractiveState(speechInput: ..., soundPlayer: ...)`; the defaults touch their plugin only when first used.

## External snap hosts

A host whose gaze is snapped outside the app (for example an OS-level overlay like Skyle X that snaps onto targets of another window) switches the in-app snap off with `state.snapActive = false` and activates the selectables itself through `GazeElementData.onActivate`. It can reuse the pure `GazeSnapEngine` (with `GazeSnapConfig`, `GazeSnapTarget` and a `GazeSnapResolver`): no timers, clocks or platform code, the caller passes time and targets with every sample and acts on the returned `GazeSnapUpdate`. The visuals (`GazePointerRing`, `GazeSnapHighlight`, `GazeSnapHighlightBox`) are provider-free and can be reused as well.

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for the layers, the data flow of a gaze sample and the layer rules.

## Versioning

The package is `0.x`: minor versions may contain breaking changes, which are marked `BREAKING` in the [CHANGELOG](CHANGELOG.md). Every release on the main branch gets an entry in the CHANGELOG, a version bump in `pubspec.yaml` and a git tag (`v0.1.0`, ...).

## Requirements

- Flutter >= 3.38.0, Dart SDK >= 3.8.0
- State management with [Riverpod](https://riverpod.dev/)
- Linux audio: see the [audioplayers Linux requirements](https://github.com/bluefireteam/audioplayers/blob/main/packages/audioplayers_linux/requirements.md)
