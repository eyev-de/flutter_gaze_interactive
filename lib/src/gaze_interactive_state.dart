//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import 'core/constants.dart';
import 'core/dwell_group.dart';
import 'core/element_data.dart';
import 'core/element_type.dart';
import 'core/gaze_clock.dart';
import 'core/gaze_pointer_style.dart';
import 'core/gaze_ref_holder.dart';
import 'core/simple_notifiers.dart';
import 'core/sound_type.enum.dart';
import 'core/sound_volume.enum.dart';
import 'diagnostics/gaze_diagnostic_sink.dart';
import 'diagnostics/gaze_error_reporter.dart';
import 'diagnostics/gaze_reachability_tracker.dart';
import 'diagnostics/gaze_sweep_stats.dart';
import 'hit_test/gaze_hit_tester.dart';
import 'pointer/gaze_idle_timer.dart';
import 'pointer/gaze_pointer_registry.dart';
import 'registry/gaze_bounds_refresher.dart';
import 'registry/gaze_element_registry.dart';
import 'routing/gaze_routing.dart';
import 'services/audioplayers_gaze_sound_player.dart';
import 'services/gaze_sound_player.dart';
import 'services/gaze_speech_input.dart';
import 'services/speech_to_text_gaze_speech_input.dart';
import 'settings/gaze_settings.dart';
import 'settings/gaze_settings_controller.dart';
import 'settings/gaze_settings_notifier.dart';
import 'settings/gaze_settings_store.dart';
import 'snap/gaze_in_app_snap.dart';
import 'snap/gaze_snap_target_builder.dart';
import 'snap/gaze_snap_view_state.dart';
import 'snap/gaze_target_lookup.dart' as lookup;

/// The entry point of the gaze layer for host apps and widgets: a thin facade over the element registry, the hit tester, the pointer registry, the
/// routing, the in-app snap runtime, the settings and the speech / sound services.
///
/// Feed it with [onGaze] (or [onPointerMove] from a custom pointer) and provide it with `GazeContext`.
class GazeInteractiveState {
  /// Creates the state; the settings are loaded from [settingsStore] right away and changes are saved to it. [speechInput] and [soundPlayer] default
  /// to the speech_to_text and audioplayers adapters, which touch their plugin only when used.
  GazeInteractiveState({required this.settingsStore, this.logger, GazeSpeechInput? speechInput, GazeSoundPlayer? soundPlayer})
    : speechInput = speechInput ?? SpeechToTextGazeSpeechInput(),
      soundPlayer = soundPlayer ?? AudioplayersGazeSoundPlayer(),
      _settingsController = GazeSettingsController(settingsStore),
      _diagnostics = GazeDiagnosticSink(logger: logger) {
    _routing = GazeRouting(_refs);
    _errors = GazeErrorReporter(_diagnostics, _clock, _stats);
    _hitTester = GazeHitTester(_registry, _routing, _errors, GazeReachabilityTracker(_diagnostics, _clock, _stats), _stats);
    _snap = GazeInAppSnap(
      targets: GazeSnapTargetBuilder(_registry, _routing, _settingsController, _errors, _clock),
      registry: _registry,
      settings: _settingsController,
      errors: _errors,
      clock: _clock,
    );
    _idle = GazeIdleTimer(onIdle: _hitTester.leaveAll, onGazeLost: _snap.gazeLost, gazeLossMs: () => _snap.engine.config.gazeLossMs);
    _boundsRefresher = GazeBoundsRefresher(_clock, _refreshBoundsGuarded, () => _refs.isBound);
    _pointerStyle = ValueNotifier(_settingsController.value.pointerStyle);
    _settingsController.addListener(() => _pointerStyle.value = _settingsController.value.pointerStyle);
  }

  /// Logger for diagnostics when no [onDiagnostic] callback is set.
  final Logger? logger;

  /// Where the [settings] are loaded from and saved to.
  final GazeSettingsStore settingsStore;

  /// The speech-to-text engine of the keyboard dictation button.
  final GazeSpeechInput speechInput;

  /// Plays the click sound of a completed selection.
  final GazeSoundPlayer soundPlayer;

  final GazeRefHolder _refs = GazeRefHolder();
  final GazeClock _clock = GazeClock();
  final GazeSweepStats _stats = GazeSweepStats();
  final GazeElementRegistry _registry = GazeElementRegistry();
  final GazePointerRegistry _pointers = GazePointerRegistry();
  final GazeSettingsController _settingsController;
  final GazeDiagnosticSink _diagnostics;
  late final GazeRouting _routing;
  late final GazeErrorReporter _errors;
  late final GazeHitTester _hitTester;
  late final GazeInAppSnap _snap;
  late final GazeIdleTimer _idle;
  late final GazeBoundsRefresher _boundsRefresher;
  late final ValueNotifier<GazePointerStyle> _pointerStyle;
  final ValueNotifier<bool> _snapActive = ValueNotifier(true);
  final ValueNotifier<GazePointerStyle?> _freeRingStyle = ValueNotifier(null);

  /// Whether the snap runtime already got the sample that [onGaze] is delivering (set by [onPointerMove]).
  bool _snapFedByPointer = false;

  // -- Widget tree binding ---------------------------------------------------------------------------------------------------------------

  /// The ref of the mounted `GazeContext`; throws before it was built.
  WidgetRef get ref => _refs.ref;

  /// Binds the ref of the `GazeContext` (called by it).
  void bindRef(WidgetRef Function() getter) {
    _refs.bind(getter);
    _boundsRefresher.watchAnimationSettle();
  }

  /// Drops the ref binding (called by `GazeContext`).
  void unbindRef() => _refs.unbind();

  // -- Settings --------------------------------------------------------------------------------------------------------------------------

  /// The current settings; usable before the first frame.
  GazeSettings get currentSettings => _settingsController.value;

  /// Notifies when the settings change.
  ValueListenable<GazeSettings> get settingsListenable => _settingsController;

  /// Replaces the settings. With [persist] false only the in-memory value changes (see [GazeSettingsController.update]).
  Future<void> updateSettings(GazeSettings settings, {bool persist = true}) => _settingsController.update(settings, persist: persist);

  /// Applies [change] to the current settings (see [updateSettings]).
  Future<void> editSettings(GazeSettings Function(GazeSettings current) change, {bool persist = true}) => _settingsController.edit(change, persist: persist);

  /// All settings as one watchable value; the per-setting providers below select from it. Change it with `notifier.update` / `notifier.edit`.
  late final settings = NotifierProvider<GazeSettingsNotifier, GazeSettings>(() => GazeSettingsNotifier(_settingsController));

  /// A provider of one field of [settings].
  Provider<T> _select<T>(T Function(GazeSettings settings) field) => Provider<T>((ref) => ref.watch(settings.select(field)));

  /// Default dwell time in ms.
  late final duration = _select((s) => s.duration);

  /// Dwell time of the keyboard group ([GazeDwellGroup.keyboard]) in ms.
  late final keyboardDuration = _select((s) => s.keyboardDuration);

  /// Resolved dwell time in ms: [overrideMs] if set, else the group's setting ([keyboardDuration] or [duration]).
  int dwellForGroup(GazeDwellGroup group, {int? overrideMs}) => currentSettings.dwellMsFor(group, overrideMs: overrideMs);

  /// Resolved dwell time in ms of [element]: its own override, else its group's setting.
  int dwellFor(GazeElementData element) => dwellForGroup(element.dwellGroup, overrideMs: element.dwellMs);

  /// Time in ms before a selectable fires again while it stays under the gaze.
  late final recoverTime = _select((s) => s.recoverTime);

  /// Click sound volume step.
  late final clickSoundVolume = _select((s) => s.clickSoundVolume);

  /// Click sound name.
  late final clickSoundType = _select((s) => s.clickSoundType);

  /// Factor applied to the dwell of a reselectable element that is selected again.
  late final reselectionAcceleration = _select((s) => s.reselectionAcceleration);

  /// Font size of the characters displayed on the keyboard keys.
  late final keyboardFontSize = _select((s) => s.keyboardFontSize);

  /// Size of the icons displayed on the keyboard keys (shift, backspace, ...).
  late final keyboardIconSize = _select((s) => s.keyboardIconSize);

  /// Font size of the labels displayed on the keyboard utility buttons (copy, paste, ...).
  late final keyboardUtilityFontSize = _select((s) => s.keyboardUtilityFontSize);

  /// Size of the icons displayed on the keyboard utility buttons.
  late final keyboardUtilityIconSize = _select((s) => s.keyboardUtilityIconSize);

  /// Maximum scroll speed of gaze scrolling.
  late final scrollFactor = _select((s) => s.scrollFactor);

  /// Radius around a fixation point inside which the gaze counts as still.
  late final fixationRadius = _select((s) => s.fixationRadius);

  /// The pointer style setting (see [pointerStyle]).
  late final pointerStyleSetting = _select((s) => s.pointerStyle);

  // Computed (runtime, NOT persisted) keyboard sizes: the size actually used to render the keys / utility buttons. When the matching size setting is
  // "auto" (<= 0) the keyboard resolves an optimal size per box (see GazeKeyboardKeySizing) and publishes it here, so other widgets can match the
  // keyboard without re-deriving the calculation. Defaults to the baseline until the keyboard has laid out at least once.

  /// The key font size the keyboard actually uses.
  late final keyboardComputedFontSize = NotifierProvider<SimpleNotifier<double>, double>(() => SimpleNotifier(gazeInteractiveDefaultKeyboardFontSize));

  /// The key icon size the keyboard actually uses.
  late final keyboardComputedIconSize = NotifierProvider<SimpleNotifier<double>, double>(() => SimpleNotifier(gazeInteractiveDefaultKeyboardIconSize));

  /// The utility button font size the keyboard actually uses.
  late final keyboardComputedUtilityFontSize = NotifierProvider<SimpleNotifier<double>, double>(
    () => SimpleNotifier(gazeInteractiveDefaultKeyboardUtilityFontSize),
  );

  /// The utility button icon size the keyboard actually uses.
  late final keyboardComputedUtilityIconSize = NotifierProvider<SimpleNotifier<double>, double>(
    () => SimpleNotifier(gazeInteractiveDefaultKeyboardUtilityIconSize),
  );

  // -- Routing and active state ----------------------------------------------------------------------------------------------------------

  /// The route whose elements react to the gaze; setting it is applied in a microtask.
  String get currentRoute => _routing.currentRoute;
  set currentRoute(String value) => _routing.currentRoute = value;

  /// Whether gaze is processed; setting it is applied in a microtask.
  bool get active => _routing.active;
  set active(bool value) => _routing.active = value;

  /// Provider of [active].
  NotifierProvider<BoolNotifier, bool> get activeStateProvider => _routing.activeProvider;

  /// Provider of [currentRoute].
  NotifierProvider<SimpleNotifier<String>, String> get currentRouteStateProvider => _routing.currentRouteProvider;

  /// The rect of the gaze pointer, updated with every sample (drives gaze scrolling).
  final currentRectStateProvider = NotifierProvider<SimpleNotifier<Rect>, Rect>(() => SimpleNotifier(Rect.zero));

  /// Route-only pre-filter that decides whether an element belongs to the current route, evaluated per element before any bounds work. Null = an
  /// element belongs when its route is null or equal to the current one.
  bool Function(String? itemRoute, String currentRoute)? get routeFilter => _routing.routeFilter;
  set routeFilter(bool Function(String? itemRoute, String currentRoute)? filter) => _routing.routeFilter = filter;

  // -- Diagnostics -----------------------------------------------------------------------------------------------------------------------

  /// Diagnostics of the hit-test sweep (element errors, "gaze arrives but no element is reachable"). Called rate-limited, never at gaze rate, and
  /// the messages carry no gaze coordinates. Null = falls back to [logger] at warning level.
  void Function(String message, {Object? error, StackTrace? stackTrace})? get onDiagnostic => _diagnostics.onDiagnostic;
  set onDiagnostic(void Function(String message, {Object? error, StackTrace? stackTrace})? callback) => _diagnostics.onDiagnostic = callback;

  /// Monotonic milliseconds used by the snap runtime (dwell clock) and the diagnostics. Replaceable in tests.
  @visibleForTesting
  int Function() get diagnosticNowMs => _clock.now;

  @visibleForTesting
  set diagnosticNowMs(int Function() now) => _clock.now = now;

  /// Debug builds only: log (rate limited) why elements under the gaze were rejected as snap targets and which pointer view draws the highlight.
  static bool get debugLogSnap => GazeSnapTargetBuilder.debugLogRejections;
  static set debugLogSnap(bool value) => GazeSnapTargetBuilder.debugLogRejections = value;

  // -- Snap and pointer look -------------------------------------------------------------------------------------------------------------

  /// Whether the in-app snap runtime drives the gaze selectables (runtime flag, NOT persisted, default true).
  ///
  /// While true every gaze sample is resolved onto the selectable under / near the gaze by a `GazeSnapEngine`, the pointer view draws the snap
  /// highlight and the element is activated through its `onActivate` once its dwell completed. Hosts whose gaze is snapped by an external driver
  /// (the Skyle overlay windows) set it to false: the engine is reset, no highlight is drawn, selectables are only activated through
  /// `GazeElementData.onActivate` from outside and the pointer view draws the plain passive pointer again.
  bool get snapActive => _snapActive.value;

  set snapActive(bool value) {
    if (_snapActive.value == value) return;
    _snapActive.value = value;
    _snap.reset();
    _hitTester.forceNextSweep();
  }

  /// Notifies when [snapActive] changes (the pointer view listens to it).
  ValueListenable<bool> get snapActiveListenable => _snapActive;

  /// Whether a selectable that stays under the gaze fires again and again (after the recovery time) instead of once until the gaze left it.
  /// Reselectable elements (keyboard keys) repeat regardless. Runtime flag, NOT persisted, default false.
  bool get snapRepeat => _snap.repeat;
  set snapRepeat(bool value) => _snap.repeat = value;

  /// What the pointer view draws of the snap: target rect, raw gaze (both global), dwell progress and fire counter.
  ValueListenable<GazeSnapViewState> get snapView => _snap.view;

  /// The screen rect the snap runtime restricts its targets to (set by the pointer view); null = no restriction.
  Rect? get snapViewport => _snap.targets.viewport;
  set snapViewport(Rect? rect) => _snap.targets.viewport = rect;

  /// Drops the snap state (held target, dwell, last fire). Called when the app becomes inactive or the route changes.
  void resetSnap() => _snap.reset();

  /// Notifies when the pointer style of the settings changes.
  ValueListenable<GazePointerStyle> get pointerStyleListenable => _pointerStyle;

  /// Look of the snap pointer (ring and highlight box): `currentSettings.pointerStyle`. Setting it changes the style in memory only (never saved);
  /// change `settings` with persistence to save it.
  GazePointerStyle get pointerStyle => _settingsController.value.pointerStyle;
  set pointerStyle(GazePointerStyle style) => unawaited(_settingsController.edit((current) => current.copyWith(pointerStyle: style), persist: false));

  /// Notifies when [freeRingStyle] changes.
  ValueListenable<GazePointerStyle?> get freeRingStyleListenable => _freeRingStyle;

  /// Optional separate look of the FREE ring (no element snapped), e.g. a paint brush; the snapped highlight box keeps [pointerStyle]. null = the
  /// free ring uses [pointerStyle] too. Runtime only, NOT persisted.
  GazePointerStyle? get freeRingStyle => _freeRingStyle.value;
  set freeRingStyle(GazePointerStyle? style) => _freeRingStyle.value = style;

  /// Optional look of the passive gaze pointer, called with its diameter and color; returning null keeps the built-in filled circle. The pointer
  /// opacity is applied around whatever it returns.
  Widget? Function(BuildContext context, WidgetRef ref, double size, Color color)? passivePointerBuilder;

  /// Whether the gaze currently goes to a custom pointer (a page with its own pointer, e.g. a game sprite). The library view then draws only the
  /// snapped box. Used by the pointer view.
  bool get currentPointerIsCustom => _pointers.currentIsCustom;

  /// Whether the pointer view [key] draws the snap highlight (only one of several mounted views does). Used by the pointer view.
  bool isSnapHighlightOwner(GlobalKey key) => _pointers.isSnapHighlightOwner(key);

  // -- Elements --------------------------------------------------------------------------------------------------------------------------

  /// The registered gaze elements (everything except pointer views).
  Iterable<GazeElementData> get registeredElements => _registry.elements;

  /// Whether the `GazeTarget` widget behind [element] is currently gaze interactive (true for elements that are not a `GazeTarget`).
  bool isGazeInteractive(GazeElementData element) => lookup.isGazeInteractive(element);

  /// The elements the gaze is looking at right now (entered by the hit-test sweep).
  List<GazeElementData> get currentGazeViews => _hitTester.current;

  /// Registers an element; widgets call it when they appear.
  void register(GazeElementData data) {
    logger?.i('GazeInteractiveLib: Register GazeInteractive: ${data.type}');
    if (data is GazePointerData) {
      _pointers.register(data);
    } else {
      _registry.register(data);
    }
  }

  /// Removes the element registered under [key]; widgets call it when they disappear.
  void unregister({required GlobalKey key, required GazeElementType type}) {
    logger?.i('GazeInteractiveLib: Unregister GazeInteractive: $type');
    if (type == GazeElementType.pointer) {
      _pointers.unregister(key);
      if (_pointers.isEmpty) {
        _hitTester.leaveAll();
        _snap.reset();
      }
    } else {
      _registry.unregister(key);
    }
  }

  /// Leaves every element the gaze is looking at and makes the next sample enter them again.
  void leaveAllGazeViews() {
    logger?.i('Leaving ${_hitTester.current.length} gaze views...');
    _hitTester.leaveAll();
  }

  /// Drops every cached element bounds (called on every scroll: scrolling moves elements without repainting them).
  void invalidateBounds() {
    _registry.invalidateBounds();
    _hitTester.forceNextSweep();
  }

  /// Re-measures the elements of the current route from the render tree (animations move elements without repainting them). Runs while anything
  /// animates, once when the last animation settled and once after a route change.
  void refreshBounds() {
    final route = _routing.currentRoute;
    _registry.refreshBounds(include: (itemRoute) => _routing.allows(itemRoute, route));
    _hitTester.forceNextSweep();
  }

  void _refreshBoundsGuarded() {
    try {
      refreshBounds();
      // ignore: avoid_catching_errors, the bound ref's widget can be gone without ever being unbound (StateError of the ref)
    } on StateError {
      _refs.unbind();
    }
  }

  // -- Gaze input ------------------------------------------------------------------------------------------------------------------------

  /// Entry point for the gaze position (global coordinates): the current pointer view handles it, the snap runtime and the entered elements follow.
  void onGaze(Offset position) {
    if (!_routing.active) return;
    _idle.touch();
    _boundsRefresher.refreshWhileAnimating();
    final pointerView = _pointers.current;
    pointerView?.onPointerMove = onPointerMove;
    _snapFedByPointer = false;
    // One throwing callback must not stop the others (nor the pointer).
    _errors.guard(pointerView, 'onGaze', () => pointerView?.onGaze?.call(position));
    // The snap runtime needs every sample. Normally the current pointer view feeds it through onPointerMove while handling the gaze (the library's
    // own view, or a page with its own pointer like the Skyle games, which feed their game-adjusted point). When it did not (no pointer view, or a
    // custom one that never calls onPointerMove, or that threw), the raw gaze is fed here, so a button is never left without its snap.
    if (!_snapFedByPointer && _snapActive.value) _errors.guard(null, 'snap', () => _snap.onGaze(position));
    _notifyEnteredElements(position);
  }

  /// Entry point for a dragged pointer: [center] with a pointer of [size]; the entered elements except [origin] get the position as gaze.
  void onDragMove(Offset center, double size, {GlobalKey? origin}) {
    if (!_routing.active) return;
    _idle.touch();
    onPointerMove(center, Size(size, size));
    _notifyEnteredElements(center, except: origin);
  }

  /// Feeds the position of the gaze pointer (global coordinates, [size] = pointer diameter) to the snap runtime and the hit-test sweep. The
  /// library's pointer view calls it for every sample; a custom pointer (a game sprite) calls it with its own adjusted point.
  void onPointerMove(Offset position, Size size) {
    if (!_routing.active) return;
    _boundsRefresher.refreshWhileAnimating();
    // Keep this every frame - it drives gaze-scroll, which relies on the rect changing.
    ref.read(currentRectStateProvider.notifier).set(Rect.fromCenter(center: position, width: size.width, height: size.height));
    // The snap engine needs every sample (switch hysteresis, dwell clock), so it runs before the sweep's movement gate.
    _snapFedByPointer = true;
    if (_snapActive.value) _errors.guard(null, 'snap', () => _snap.onGaze(position));
    if (_pointers.current != null) _hitTester.onPointerMove(position, size);
  }

  void _notifyEnteredElements(Offset position, {GlobalKey? except}) {
    for (final element in _hitTester.current) {
      if (element.key == except) continue;
      _errors.guard(element, 'onGaze', () => element.onGaze?.call(position));
    }
  }

  // -- Sound -----------------------------------------------------------------------------------------------------------------------------

  /// Plays the configured click sound; with [defaultVolume] the default volume instead of the configured one.
  Future<void> playClickSound({bool defaultVolume = false}) async {
    final settings = currentSettings;
    final volume = defaultVolume ? SoundVolume.getDefault() : SoundVolume.getByNumber(settings.clickSoundVolume);
    await soundPlayer.playClick(type: SoundType.getByName(settings.clickSoundType), volume: volume);
  }
}
