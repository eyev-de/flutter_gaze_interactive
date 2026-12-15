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

import 'core/gaze_click_sound_type.enum.dart';
import 'core/gaze_click_sound_volume.enum.dart';
import 'core/gaze_clock.dart';
import 'core/gaze_element_data.dart';
import 'core/gaze_element_type.enum.dart';
import 'core/gaze_keyboard_field_semantics.dart';
import 'core/gaze_pointer_style.dart';
import 'core/gaze_ref_holder.dart';
import 'core/gaze_simple_notifiers.dart';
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
import 'widgets/scrollable/gaze_scroll_semantics.dart';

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
    _snap.activeListenable.addListener(_hitTester.forceNextSweep);
  }

  /// Logger for diagnostics when no [onDiagnostic] callback is set.
  final Logger? logger;

  /// Where the [settings] are loaded from and saved to.
  final GazeSettingsStore settingsStore;

  /// The speech-to-text engine (used by the keyboard dictation button).
  final GazeSpeechInput speechInput;

  /// Plays the click sound of a completed selection.
  final GazeSoundPlayer soundPlayer;

  final GazeRefHolder _refs = GazeRefHolder();
  final GazeClock _clock = GazeClock();
  final GazeSweepStats _stats = GazeSweepStats();
  final GazeElementRegistry _registry = GazeElementRegistry();
  final GazePointerRegistry _pointers = GazePointerRegistry();
  final GazeScrollSemantics _scrollSemantics = GazeScrollSemantics();
  final GazeKeyboardFieldSemantics _keyboardFieldSemantics = GazeKeyboardFieldSemantics();
  final GazeSettingsController _settingsController;
  final GazeDiagnosticSink _diagnostics;
  late final GazeRouting _routing;
  late final GazeErrorReporter _errors;
  late final GazeHitTester _hitTester;
  late final GazeInAppSnap _snap;
  late final GazeIdleTimer _idle;
  late final GazeBoundsRefresher _boundsRefresher;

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

  /// Replaces the settings. With [persist] false only the in-memory value changes (see [GazeSettingsController.update]).
  Future<void> updateSettings(GazeSettings settings, {bool persist = true}) => _settingsController.update(settings, persist: persist);

  /// Applies [change] to the current settings (see [updateSettings]).
  Future<void> editSettings(GazeSettings Function(GazeSettings current) change, {bool persist = true}) => _settingsController.edit(change, persist: persist);

  /// All settings as one watchable value, the one way to read them; the per-setting providers below select from it. Change it with [updateSettings]
  /// / [editSettings] or `notifier.update` / `notifier.edit`.
  late final settings = NotifierProvider<GazeSettingsNotifier, GazeSettings>(() => GazeSettingsNotifier(_settingsController));

  /// A provider of one field of [settings].
  Provider<T> _select<T>(T Function(GazeSettings settings) field) => Provider<T>((ref) => ref.watch(settings.select(field)));

  /// Default dwell time in ms.
  late final duration = _select((s) => s.duration);

  /// Dwell time of the keyboard group (`GazeDwellGroup.keyboard`) in ms.
  late final keyboardDuration = _select((s) => s.keyboardDuration);

  /// Time in ms before a selectable fires again while it stays under the gaze.
  late final recoverTime = _select((s) => s.recoverTime);

  /// Click sound volume step.
  late final clickSoundVolume = _select((s) => s.clickSoundVolume);

  /// Click sound name.
  late final clickSoundType = _select((s) => s.clickSoundType);

  /// Factor applied to the dwell of a reselectable element that is selected again.
  late final reselectionAcceleration = _select((s) => s.reselectionAcceleration);

  /// Maximum scroll speed of gaze scrolling.
  late final scrollFactor = _select((s) => s.scrollFactor);

  /// The pointer style of the settings: the look of the snap pointer (ring and highlight box). Set it in memory only with `editSettings(..., persist:
  /// false)`.
  late final pointerStyleSetting = _select((s) => s.pointerStyle);

  // -- Routing and active state ----------------------------------------------------------------------------------------------------------

  /// The route whose elements react to the gaze; setting it is applied in a microtask.
  String get currentRoute => _routing.currentRoute;
  set currentRoute(String value) => _routing.currentRoute = value;

  /// Whether gaze is processed; setting it is applied in a microtask.
  bool get active => _routing.active;
  set active(bool value) => _routing.active = value;

  /// Provider of [active].
  NotifierProvider<GazeBoolNotifier, bool> get activeStateProvider => _routing.activeProvider;

  /// Provider of [currentRoute].
  NotifierProvider<GazeSimpleNotifier<String>, String> get currentRouteStateProvider => _routing.currentRouteProvider;

  /// The rect of the gaze pointer, updated with every sample (drives gaze scrolling).
  NotifierProvider<GazeSimpleNotifier<Rect>, Rect> get currentRectStateProvider => _pointers.rectProvider;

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

  // -- Snap and pointer ------------------------------------------------------------------------------------------------------------------

  /// The in-app snap runtime and its runtime switches; the library widgets use it directly, hosts use [snapActive], [snapRepeat], [snapView] and
  /// [freeRingStyle].
  GazeInAppSnap get snap => _snap;

  /// The pointer part (registered pointer views, pointer rect, passive pointer look); for the library widgets, hosts use
  /// [currentRectStateProvider] and [passivePointerBuilder].
  GazePointerRegistry get pointers => _pointers;

  /// Whether the pointer views draw the gaze pointer (runtime flag, NOT persisted, default true). Hosts operated with an OS pointer instead of the
  /// gaze (iOS AssistiveTouch while the in-app gaze is off) set it to false: every `GazePointerView` is hidden but stays mounted.
  bool get pointerVisible => _pointers.visible.value;
  set pointerVisible(bool value) => _pointers.visible.value = value;

  /// Notifies when [pointerVisible] changes.
  ValueListenable<bool> get pointerVisibleListenable => _pointers.visible;

  /// Whether the in-app snap runtime drives the gaze selectables (runtime flag, NOT persisted, default true). Hosts whose gaze is snapped by an
  /// external driver (e.g. an overlay window) set it to false: the runtime is reset, no highlight is drawn, selectables are only activated through
  /// `GazeElementData.onActivate` from outside and the pointer view draws the plain passive pointer again.
  bool get snapActive => _snap.active;
  set snapActive(bool value) => _snap.active = value;

  /// Notifies when [snapActive] changes.
  ValueListenable<bool> get snapActiveListenable => _snap.activeListenable;

  /// Whether a selectable that stays under the gaze fires again and again (after the recovery time) instead of once until the gaze left it.
  /// Reselectable elements (keyboard keys) repeat regardless. Runtime flag, NOT persisted, default false.
  bool get snapRepeat => _snap.repeat;
  set snapRepeat(bool value) => _snap.repeat = value;

  /// Whether the scroll views inside a `GazeScrollable` keep their platform scroll semantics, i.e. implicit scrolling (runtime flag, NOT persisted,
  /// default true). Hosts that are operated through an OS pointer with snapping (iOS AssistiveTouch "Snap to Item") while the in-app gaze is off set
  /// it to false: iOS then no longer reports the scroll area as one large element, the elements inside become snappable and scrolling works by
  /// hovering the pointer over the scroll edge zones. Trade-off: VoiceOver / AssistiveTouch scroll gestures and the implicit scroll to off-screen
  /// items are lost while false, and a scroll view with its own explicit `physics` keeps its implicit scrolling (the outermost physics decides).
  bool get scrollSemantics => _scrollSemantics.enabled;
  set scrollSemantics(bool value) => _scrollSemantics.enabled = value;

  /// Notifies when [scrollSemantics] changes.
  ValueListenable<bool> get scrollSemanticsListenable => _scrollSemantics.listenable;

  /// Whether the keyboard's text field is reported to the platform accessibility (runtime flag, NOT persisted, default true). Hosts operated with an
  /// OS pointer that snaps to accessibility elements (iOS AssistiveTouch "Snap to Item") set it to false: the read-only field is no snap target
  /// then (nothing happens on it), while the keyboard's buttons inside it, e.g. the microphone, stay selectable.
  bool get keyboardFieldSemantics => _keyboardFieldSemantics.enabled;
  set keyboardFieldSemantics(bool value) => _keyboardFieldSemantics.enabled = value;

  /// Notifies when [keyboardFieldSemantics] changes.
  ValueListenable<bool> get keyboardFieldSemanticsListenable => _keyboardFieldSemantics.listenable;

  /// What the pointer view draws of the snap: target rect, raw gaze (both global), dwell progress and fire counter.
  ValueListenable<GazeSnapViewState> get snapView => _snap.view;

  /// Optional separate look of the FREE ring (no element snapped), e.g. a paint brush; the snapped highlight box keeps the pointer style of the
  /// settings. Null = the free ring uses the pointer style too. Runtime only, NOT persisted.
  GazePointerStyle? get freeRingStyle => _snap.freeRingStyle.value;
  set freeRingStyle(GazePointerStyle? style) => _snap.freeRingStyle.value = style;

  /// Optional look of the passive gaze pointer, called with its diameter and color; returning null keeps the built-in filled circle. The pointer
  /// opacity is applied around whatever it returns.
  Widget? Function(BuildContext context, WidgetRef ref, double size, Color color)? get passivePointerBuilder => _pointers.passivePointerBuilder;
  set passivePointerBuilder(Widget? Function(BuildContext context, WidgetRef ref, double size, Color color)? builder) =>
      _pointers.passivePointerBuilder = builder;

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
    _pointers.markGaze();
    _idle.touch();
    _boundsRefresher.refreshWhileAnimating();
    final pointerView = _pointers.current;
    pointerView?.onPointerMove = onPointerMove;
    _snap.beginSample();
    // One throwing callback must not stop the others (nor the pointer).
    _errors.guard(pointerView, 'onGaze', () => pointerView?.onGaze?.call(position));
    // The snap runtime needs every sample. Normally the current pointer view feeds it through onPointerMove while handling the gaze (the library's
    // own view, or a page with its own pointer, such as a game, which feeds their game-adjusted point). When it did not (no pointer view, or a
    // custom one that never calls onPointerMove, or that threw), the raw gaze is fed here, so a button is never left without its snap.
    _snap.feedRawGaze(position);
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
    _pointers.report(ref, position, size);
    // The snap engine needs every sample (switch hysteresis, dwell clock), so it runs before the sweep's movement gate.
    _snap.feedPointer(position);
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
    final settings = _settingsController.value;
    final volume = defaultVolume ? GazeClickSoundVolume.getDefault() : GazeClickSoundVolume.getByNumber(settings.clickSoundVolume);
    await soundPlayer.playClick(type: GazeClickSoundType.getByName(settings.clickSoundType), volume: volume);
  }
}
