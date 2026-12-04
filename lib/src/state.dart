//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../api.dart';
import 'core/extensions.dart';
import 'core/local_store_notifiers.dart';
import 'core/sound_player.util.dart';
import 'snap/gaze_in_app_snap.dart';

part 'state.g.dart';

final gazeInteractiveProvider = Provider<GazeInteractiveState>((ref) => throw UnimplementedError());

class GazeInteractiveState {
  GazeInteractiveState({required this.sharedPreferences, this.logger, this.persistSettings = true}) {
    AudioCache.instance.prefix = '';
  }

  WidgetRef Function()? _refGetter;

  WidgetRef get ref {
    final getter = _refGetter;
    if (getter == null) {
      throw StateError('GazeInteractiveState.ref accessed before GazeContext was built');
    }
    return getter();
  }

  void bindRef(WidgetRef Function() getter) {
    _refGetter = getter;
    _watchAnimationSettle();
  }

  void unbindRef() {
    _refGetter = null;
  }

  final Logger? logger;
  final SharedPreferences sharedPreferences;

  /// When false, no persisted setting of this state ever writes [sharedPreferences]: updating a setting only changes its in-memory value.
  /// For secondary engines (e.g. an overlay) that read the settings owned by the main engine.
  final bool persistSettings;

  PredicateReturnState Function(GazeShape element, GazeShape gazePointer, String itemRoute, String currentRoute)? predicate;

  /// Cheap route-only pre-filter, evaluated per element BEFORE any RenderObject / paint-bounds work in the hit-test sweep.
  /// Returning false skips the element for this sample (it is left if it was entered). Null = every element is measured.
  bool Function(String? itemRoute, String currentRoute)? routeFilter;

  /// Diagnostics of the hit-test sweep (element errors, "gaze arrives but no element is reachable"). Called rate-limited, never at
  /// gaze rate. Messages carry no gaze coordinates. Null = falls back to [logger] at warning level.
  void Function(String message, {Object? error, StackTrace? stackTrace})? onDiagnostic;

  final Stopwatch _diagnosticClock = Stopwatch()..start();

  /// Monotonic milliseconds used by the snap runtime (dwell clock), the diagnostics rate limits and the unreachable-episode detection. Replaceable in
  /// tests.
  @visibleForTesting
  late int Function() diagnosticNowMs = () => _diagnosticClock.elapsedMilliseconds;

  /// The in-app snap-to-item runtime: the only way a gaze selectable is activated by gaze while [snapActive] is on.
  late final GazeInAppSnap _snap = GazeInAppSnap(this, nowMs: () => diagnosticNowMs());

  final ValueNotifier<bool> _snapActive = ValueNotifier(true);

  /// Whether the in-app snap runtime drives the gaze selectables (runtime flag, NOT persisted, default true).
  ///
  /// While true every gaze sample is resolved onto the selectable under / near the gaze by a `GazeSnapEngine`, the pointer view draws the snap
  /// highlight and the element is activated through its `onActivate` once its dwell completed. The hit-test sweep still runs for all other
  /// elements. Hosts whose gaze is snapped by an external driver (the Skyle overlay windows) set it to false: the engine is reset, no highlight is
  /// drawn, selectables are not activated by gaze at all (only through `GazeElementData.onActivate` from outside) and the pointer view draws the
  /// plain passive pointer again.
  bool get snapActive => _snapActive.value;

  set snapActive(bool value) {
    if (_snapActive.value == value) return;
    _snapActive.value = value;
    _snap.reset();
    // Re-run the element sweep for the new mode on the next sample.
    _lastSweepPosition = null;
  }

  /// Notifies when [snapActive] changes (the pointer view listens to it).
  ValueListenable<bool> get snapActiveListenable => _snapActive;

  /// Whether a selectable that stays under the gaze fires again and again (after the recovery time) instead of once until the gaze left it.
  /// Reselectable elements (keyboard keys) repeat regardless. Runtime flag, NOT persisted, default false.
  bool snapRepeat = false;

  final ValueNotifier<GazePointerStyle?> _pointerStyle = ValueNotifier(null);

  /// Notifies when the host-set pointer style changes; null = derived from the pointer settings.
  ValueListenable<GazePointerStyle?> get pointerStyleListenable => _pointerStyle;

  /// Look of the snap pointer (ring and highlight box). Defaults to a style derived from the library pointer settings (passive pointer color, pointer
  /// size and pointer opacity). Set it to override; set it to null to go back to the derived one. Runtime only, NOT persisted.
  GazePointerStyle get pointerStyle => _pointerStyle.value ?? derivedPointerStyle();

  set pointerStyle(GazePointerStyle? style) => _pointerStyle.value = style;

  /// Debug builds only: log (rate limited) why elements under the gaze were rejected as snap targets and which pointer view draws the highlight.
  static bool get debugLogSnap => GazeInAppSnap.debugLogRejections;

  static set debugLogSnap(bool value) => GazeInAppSnap.debugLogRejections = value;

  final ValueNotifier<GazePointerStyle?> _freeRingStyle = ValueNotifier(null);

  /// Notifies when [freeRingStyle] changes.
  ValueListenable<GazePointerStyle?> get freeRingStyleListenable => _freeRingStyle;

  /// Optional separate look of the FREE ring (no element snapped), e.g. a paint brush; the snapped highlight box keeps [pointerStyle], so it never
  /// turns into a filled blob over the button. null = the free ring uses [pointerStyle] too. Runtime only, NOT persisted.
  GazePointerStyle? get freeRingStyle => _freeRingStyle.value;

  set freeRingStyle(GazePointerStyle? style) => _freeRingStyle.value = style;

  /// The style derived from the pointer settings of this engine (what [pointerStyle] is while the host did not set one).
  GazePointerStyle derivedPointerStyle() =>
      GazePointerStyle(colorArgb: ref.read(pointerColorPassive).color.toARGB32(), size: ref.read(pointerSize), opacity: ref.read(pointerOpacity));

  /// What the pointer view draws of the snap: target rect, raw gaze (both global), dwell progress and fire counter.
  ValueListenable<GazeSnapViewState> get snapView => _snap.view;

  /// Internal: the screen rect the snap runtime restricts its targets to (set by the pointer view); null = no restriction.
  Rect? snapViewport;

  /// Drops the snap state (held target, dwell, last fire). Called when the app becomes inactive or the route changes.
  void resetSnap() => _snap.reset();

  /// Optional look of the passive gaze pointer (the default [GazePointerType]). Called with the
  /// pointer's diameter and color; returning null keeps the built-in filled circle. The pointer
  /// opacity is applied around whatever it returns.
  Widget? Function(BuildContext context, WidgetRef ref, double size, Color color)? passivePointerBuilder;

  String get currentRoute => ref.read(currentRouteStateProvider);

  set currentRoute(String value) {
    if (ref.read(currentRouteStateProvider) != value) {
      scheduleMicrotask(() {
        ref.read(currentRouteStateProvider.notifier).set(value);
      });
    }
  }

  bool get active => ref.read(activeStateProvider);

  set active(bool value) {
    if (ref.read(activeStateProvider) != value) {
      // Defer via microtask, not Future.delayed(0). The defer guards against
      // callers that might assign during a Riverpod build phase, but
      // Future.delayed schedules a Timer that only fires on the next
      // event-loop tick -- so an `await` of an already-resolved Future
      // (microtask hop) wouldn't drain it, and code that reads `active`
      // right after setting it would see the stale value. A microtask
      // drains before the next await returns.
      scheduleMicrotask(() {
        ref.read(activeStateProvider.notifier).set(value);
      });
    }
  }

  final activeStateProvider = NotifierProvider<BoolNotifier, bool>(() => BoolNotifier(true));

  final currentRouteStateProvider = NotifierProvider<SimpleNotifier<String>, String>(() => SimpleNotifier(''));

  final currentRectStateProvider = NotifierProvider<SimpleNotifier<Rect>, Rect>(() => SimpleNotifier(Rect.zero));

  final List<GazeElementData> _registeredGazeViews = [];
  List<GazeElementData> _currentGazeViews = [];

  /// Keys of the selectables in [_currentGazeViews] that were entered while NOT gaze interactive (entered freely, see
  /// [_getNewListOfActiveGazeElements]). Such an element runs no dwell that can fire; when it turns interactive while still looked at (e.g. the
  /// previously selected option of a slider becomes selectable again once a neighbour was picked), it is left and entered again so its dwell
  /// starts. Without this it stayed dead until the gaze left it completely.
  final Set<GlobalKey> _enteredNonInteractive = {};

  void leaveAllGazeViews() {
    logger?.i('Leaving ${_currentGazeViews.length} gaze views...');
    for (final gazeView in _currentGazeViews) {
      try {
        gazeView.onGazeLeave?.call();
      } catch (error, stackTrace) {
        _noteElementError(gazeView, 'onGazeLeave', error, stackTrace);
      }
    }
    _currentGazeViews.clear();
    _enteredNonInteractive.clear();
    // Force the next sample to re-run the element sweep. Without this, the
    // movement gate in onPointerMove keeps a steady fixation (smoothed gaze
    // drifting < 4px) from ever re-entering the element it was just forced to
    // leave -- e.g. after a blink trips the 100ms idle timeout, the element
    // under the unchanged gaze position would stay dead until the gaze moves.
    _lastSweepPosition = null;
  }

  /// Drops every registered element's cached paint bounds so the next sweep
  /// recomputes them live from the render tree (`globalPaintBounds`).
  ///
  /// Called on every ScrollNotification (see GazeContext): scrolling moves
  /// list items WITHOUT repainting them -- items sit behind RepaintBoundaries
  /// (ListView's addRepaintBoundaries default) whose retained layers are just
  /// re-offset, and pure scrolling re-runs neither their layout (identical
  /// constraints short-circuit) nor their paint. GazeBoundsReporter reports
  /// only on paint, so without this the cached bounds would keep the
  /// pre-scroll positions and gaze would hit-test against stale rects.
  /// The cache refills naturally on each element's next real paint.
  void invalidateBounds() {
    for (final element in _registeredGazeViews) {
      element.cachedBounds = null;
    }
    // Scrolling moves elements under a potentially still gaze -- bypass the
    // movement gate so the next sample re-sweeps against the fresh bounds.
    _lastSweepPosition = null;
  }

  /// Re-measures every registered element on the current route from the render tree and stores the result in `cachedBounds`.
  ///
  /// GazeBoundsReporter only reports when an element paints. An ancestor transform that animates (a route's slide transition, a scale / slide /
  /// scroll animation) moves the element WITHOUT repainting it whenever a RepaintBoundary sits in between (every route has one): the boundary's
  /// retained layer is just re-offset. An element that first painted mid-animation therefore kept its mid-animation rect forever. This is the
  /// remedy: it runs while anything animates (throttled, driven by the gaze samples), once when the last animation settled (driven by the frame
  /// loop, see [_watchAnimationSettle]) and once after a route change (GazeContext). Elements of other routes are skipped (their page is either
  /// offstage or re-measured by the route change refresh), and an element that cannot be measured keeps its previous bounds.
  void refreshBounds() {
    final route = currentRoute;
    final filter = routeFilter;
    for (final element in _registeredGazeViews) {
      final itemRoute = element.route;
      if (filter != null ? !filter(itemRoute, route) : (itemRoute != null && itemRoute != route)) continue;
      element.cachedBounds = element.key.globalPaintBounds ?? element.cachedBounds;
    }
    // The elements may have moved under a still gaze: bypass the movement gate so the next sample re-sweeps.
    _lastSweepPosition = null;
  }

  /// Minimum gap between two in-flight [refreshBounds] runs while something animates.
  static const _boundsRefreshWhileAnimatingMs = 50;
  int _lastBoundsRefreshMs = -1000000;
  bool _animationsRunning = false;
  bool _animationWatcherRegistered = false;

  /// Called per gaze sample: while any animation is running (`SchedulerBinding.transientCallbackCount`, an O(1) read), cached bounds can be stale
  /// even though nothing repainted, so they are re-measured at most every [_boundsRefreshWhileAnimatingMs]. Costs nothing while the UI is still.
  void _refreshBoundsWhileAnimating() {
    if (SchedulerBinding.instance.transientCallbackCount == 0) return;
    final now = diagnosticNowMs();
    if (now - _lastBoundsRefreshMs < _boundsRefreshWhileAnimatingMs) return;
    _lastBoundsRefreshMs = now;
    refreshBounds();
  }

  /// Registers (once) a persistent frame callback that re-measures all bounds in the frame in which the last running animation ended: the settled
  /// geometry is what the gaze must hit, and it is exactly the state a RepaintBoundary hides from GazeBoundsReporter. Frame driven, so it also
  /// works when no gaze sample arrives during the animation. Holds the state weakly (persistent frame callbacks can not be removed).
  void _watchAnimationSettle() {
    if (_animationWatcherRegistered) return;
    _animationWatcherRegistered = true;
    final weak = WeakReference<GazeInteractiveState>(this);
    SchedulerBinding.instance.addPersistentFrameCallback((_) {
      final state = weak.target;
      if (state == null || state._refGetter == null) return;
      if (SchedulerBinding.instance.transientCallbackCount > 0) {
        state._animationsRunning = true;
      } else if (state._animationsRunning) {
        state._animationsRunning = false;
        try {
          state.refreshBounds();
          // ignore: avoid_catching_errors, the bound ref's widget can be gone without ever being unbound (StateError of the ref)
        } on StateError {
          // Nothing to measure: drop the stale binding.
          state._refGetter = null;
        }
      }
    });
  }

  final ListQueue<GazePointerData> _listOfGazePointerViews = ListQueue<GazePointerData>();

  /// The pointer view that receives the gaze: the most recently registered one whose route is still active. A page with its own pointer that is
  /// being popped stays registered until its exit transition has finished; it is skipped right away, so the pointer below takes over the gaze
  /// immediately instead of only after the transition (the gaze used to drive the invisible, sliding-out pointer meanwhile).
  GazePointerData? get _currentGazePointerView {
    for (final view in _listOfGazePointerViews.toList().reversed) {
      if (view.isOnActiveRoute?.call() ?? true) return view;
    }
    return _listOfGazePointerViews.isEmpty ? null : _listOfGazePointerViews.last;
  }

  /// Whether the pointer view [key] is the one that draws the snap highlight: an app-level view (outside any route) if one draws it, else the most
  /// recently registered drawing view whose route is still active (see `GazePointerData.drawsSnapHighlight` / `isAppLevel`). Several pointer views
  /// can be mounted at once and the highlight is global, so only one draws it - otherwise ring and box would be painted twice. Internal, used by the
  /// pointer view.
  /// Internal: whether the gaze currently goes to a custom pointer (a page that registers its own `GazePointerData` and draws its own pointer,
  /// e.g. a game sprite). The library view then draws only the snapped box, not a second free ring.
  bool get currentPointerIsCustom => !(_currentGazePointerView?.drawsSnapHighlight ?? true) && !(_currentGazePointerView?.isAppLevel ?? false);

  bool isSnapHighlightOwner(GlobalKey key) {
    final views = _listOfGazePointerViews.toList().reversed;
    // An app-level view (outside any route) paints above every page and dialog: it draws, wherever other views sit (kept-alive or offstage pages
    // may still register views on active routes, which would draw invisibly).
    for (final view in views) {
      if (view.drawsSnapHighlight && view.isAppLevel) return view.key == key;
    }
    for (final view in views) {
      if (!view.drawsSnapHighlight) continue;
      if (view.isOnActiveRoute?.call() ?? true) return view.key == key;
    }
    return false;
  }

  Timer? _cursorIdleTimer;
  Timer? _snapGazeLossTimer;

  void _resetCursorIdleTimer() {
    _cursorIdleTimer?.cancel();
    _cursorIdleTimer = Timer(const Duration(milliseconds: gazeInteractiveCursorIdleTimeoutMs), _onCursorIdle);
    // The held snap target survives short gaps (blinks freeze its dwell, see GazeSnapConfig.freezeGapMs) and is only dropped once the gaze
    // stayed away for GazeSnapConfig.gazeLossMs - the same tolerance as the Skyle X overlay snap.
    _snapGazeLossTimer?.cancel();
    _snapGazeLossTimer = Timer(Duration(milliseconds: _snap.engine.config.gazeLossMs), _snap.gazeLost);
  }

  void _onCursorIdle() {
    leaveAllGazeViews();
    final pointerView = _currentGazePointerView;
    try {
      pointerView?.onIdle?.call();
    } catch (error, stackTrace) {
      _noteElementError(pointerView, 'onIdle', error, stackTrace);
    }
  }

  List<GazeElementData> get currentGazeViews => _currentGazeViews;

  late final duration = NotifierProvider<GazeInteractiveDurationLocalNotifier, int>(
    () => GazeInteractiveDurationLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  /// Dwell time of the keyboard group ([GazeDwellGroup.keyboard]) in ms. Initialised from [duration]'s stored value when it was never stored.
  late final keyboardDuration = NotifierProvider<GazeInteractiveKeyboardDurationLocalNotifier, int>(
    () => GazeInteractiveKeyboardDurationLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  /// Resolved dwell time in ms: [overrideMs] if set, else the group's setting ([keyboardDuration] or [duration]).
  int dwellForGroup(GazeDwellGroup group, {int? overrideMs}) => overrideMs ?? ref.read(group == GazeDwellGroup.keyboard ? keyboardDuration : duration);

  /// Resolved dwell time in ms of [element]: its own override, else its group's setting.
  int dwellFor(GazeElementData element) => dwellForGroup(element.dwellGroup, overrideMs: element.dwellMs);

  late final recoverTime = NotifierProvider<GazeInteractiveRecoverTimeLocalNotifier, int>(
    () => GazeInteractiveRecoverTimeLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  late final clickSoundVolume = NotifierProvider<GazeInteractiveClickSoundVolumeLocalNotifier, int>(
    () => GazeInteractiveClickSoundVolumeLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  late final clickSoundType = NotifierProvider<GazeInteractiveClickSoundTypeLocalNotifier, String>(
    () => GazeInteractiveClickSoundTypeLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  late final reselectionAcceleration = NotifierProvider<GazeInteractiveReselectionAccelerationNotifier, double>(
    () => GazeInteractiveReselectionAccelerationNotifier(sharedPreferences, persist: persistSettings),
  );

  // font size of the characters displayed on the keyboard keys
  late final keyboardFontSize = NotifierProvider<GazeInteractiveKeyboardFontSizeLocalNotifier, double>(
    () => GazeInteractiveKeyboardFontSizeLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  // size of the icons displayed on the keyboard keys (shift, backspace, ...)
  late final keyboardIconSize = NotifierProvider<GazeInteractiveKeyboardIconSizeLocalNotifier, double>(
    () => GazeInteractiveKeyboardIconSizeLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  // font size of the labels displayed on the keyboard utility buttons (copy, paste, ...)
  late final keyboardUtilityFontSize = NotifierProvider<GazeInteractiveKeyboardUtilityFontSizeLocalNotifier, double>(
    () => GazeInteractiveKeyboardUtilityFontSizeLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  // size of the icons displayed on the keyboard utility buttons (copy, paste, ...)
  late final keyboardUtilityIconSize = NotifierProvider<GazeInteractiveKeyboardUtilityIconSizeLocalNotifier, double>(
    () => GazeInteractiveKeyboardUtilityIconSizeLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  // Computed (runtime, NOT persisted) keyboard sizes: the size actually used to render the keys / utility buttons.
  // When the matching size variable above is "auto" (<= 0) the keyboard resolves an optimal size per box (see GazeKeyboardKeySizing)
  // and publishes it here so other widgets can match the keyboard without re-deriving the calculation. When the user sets a fixed
  // size, the keyboard publishes that same value. Defaults to the baseline until the keyboard has laid out at least once.
  late final keyboardComputedFontSize = NotifierProvider<SimpleNotifier<double>, double>(() => SimpleNotifier(gazeInteractiveDefaultKeyboardFontSize));
  late final keyboardComputedIconSize = NotifierProvider<SimpleNotifier<double>, double>(() => SimpleNotifier(gazeInteractiveDefaultKeyboardIconSize));
  late final keyboardComputedUtilityFontSize = NotifierProvider<SimpleNotifier<double>, double>(
    () => SimpleNotifier(gazeInteractiveDefaultKeyboardUtilityFontSize),
  );
  late final keyboardComputedUtilityIconSize = NotifierProvider<SimpleNotifier<double>, double>(
    () => SimpleNotifier(gazeInteractiveDefaultKeyboardUtilityIconSize),
  );

  late final scrollFactor = NotifierProvider<GazeInteractiveScrollFactorLocalNotifier, double>(
    () => GazeInteractiveScrollFactorLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  /// Pointer Settings

  // GazePointerType: passive (static circle)
  late final pointerColorPassive = NotifierProvider<GazeInteractivePointerColorPassiveLocalNotifier, String>(
    () => GazeInteractivePointerColorPassiveLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  // GazePointerType: active (static circle)
  late final pointerColorActive = NotifierProvider<GazeInteractivePointerColorActiveLocalNotifier, String>(
    () => GazeInteractivePointerColorActiveLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  // applied opacity of the circle in specified color
  late final pointerOpacity = NotifierProvider<GazeInteractivePointerOpacityLocalNotifier, double>(
    () => GazeInteractivePointerOpacityLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  // size of gaze pointer circle (default: 50)
  late final pointerSize = NotifierProvider<GazeInteractivePointerSizeLocalNotifier, double>(
    () => GazeInteractivePointerSizeLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  late final fixationRadius = NotifierProvider<GazeInteractiveFixationRadiusLocalNotifier, double>(
    () => GazeInteractiveFixationRadiusLocalNotifier(sharedPreferences, persist: persistSettings),
  );

  void register(GazeElementData data) {
    logger?.i('GazeInteractiveLib: Register GazeInteractive: ${data.type}:');
    if (data.type == GazeElementType.pointer) {
      // Idempotent per key (a re-registration, e.g. on activate, must not leave a duplicate that outlives the single unregister).
      if (!_listOfGazePointerViews.any((element) => element.key == data.key)) _listOfGazePointerViews.add(data as GazePointerData);
    } else {
      final exists = _registeredGazeViews.where((element) => element.key == data.key);
      if (exists.isEmpty) _registeredGazeViews.add(data);
    }
    logger?.i('GazeInteractiveLib: List of GazeListViews contains ${_registeredGazeViews.length} elemenst.');
    logger?.i('GazeInteractiveLib: List of GazePointerViews contains ${_listOfGazePointerViews.length} elements.');
  }

  void unregister({required GlobalKey key, required GazeElementType type}) {
    logger?.i('GazeInteractiveLib: Unregister GazeInteractive: $type');
    if (type == GazeElementType.pointer) {
      _listOfGazePointerViews.removeWhere((element) => element.key == key);
      if (_listOfGazePointerViews.isEmpty) {
        leaveAllGazeViews();
        _snap.reset();
      }
    } else {
      _registeredGazeViews.removeWhere((element) => element.key == key);
    }
    logger?.i('GazeInteractiveLib: List of GazeListViews contains ${_registeredGazeViews.length} elemenst.');
    logger?.i('GazeInteractiveLib: List of GazePointerViews contains ${_listOfGazePointerViews.length} elements.');
  }

  /// API endpoint for updating the current gaze position.
  void onGaze(Offset position) {
    final active = ref.read(activeStateProvider);
    if (!active) return;
    _resetCursorIdleTimer();
    _refreshBoundsWhileAnimating();
    // Ensure pointer is set up - this will trigger onPointerMove callback
    final pointerView = _currentGazePointerView;
    pointerView?.onPointerMove = onPointerMove;
    _snapFedByPointer = false;
    // One throwing callback must not stop the others (nor the pointer).
    try {
      pointerView?.onGaze?.call(position);
    } catch (error, stackTrace) {
      _noteElementError(pointerView, 'onGaze', error, stackTrace);
    }
    // The snap runtime needs every sample. Normally the current pointer view feeds it through onPointerMove while handling the gaze (the library's
    // own view, or a page with its own pointer like the Skyle games, which feed their game-adjusted point). When it did not (no pointer view, or a
    // custom one that never calls onPointerMove, or that threw), the raw gaze is fed here, so a button is never left without its snap.
    if (!_snapFedByPointer && _snapActive.value) _guardSnap(() => _snap.onGaze(position));
    // Process gaze for active views
    for (final view in _currentGazeViews) {
      try {
        view.onGaze?.call(position);
      } catch (error, stackTrace) {
        _noteElementError(view, 'onGaze', error, stackTrace);
      }
    }
  }

  void onDragMove(Offset center, double size, {GlobalKey? origin}) {
    if (!ref.read(activeStateProvider)) return;
    _resetCursorIdleTimer();
    onPointerMove(center, Size(size, size));
    for (final view in _currentGazeViews) {
      if (origin != null && view.key == origin) continue;
      try {
        view.onGaze?.call(center);
      } catch (error, stackTrace) {
        _noteElementError(view, 'onGaze', error, stackTrace);
      }
    }
  }

  /// API endpoint for signaling a fixation.
  void onFixation() {
    final active = ref.read(activeStateProvider);
    if (active) {
      final pointerView = _currentGazePointerView;
      try {
        pointerView?.onFixation?.call();
      } catch (error, stackTrace) {
        _noteElementError(pointerView, 'onFixation', error, stackTrace);
      }
    }
  }

  Offset? _lastSweepPosition;
  static const double _sweepThresholdSq = 16; // 4px, squared
  // Upper bound on how long the movement gate may suppress the sweep: elements
  // can appear, disappear or toggle interactivity under a perfectly still gaze
  // (dialogs opening, hidden targets becoming visible), so re-sweep
  // periodically even without movement.
  static const int _sweepMaxAgeMs = 200;
  final Stopwatch _sweepAge = Stopwatch()..start();

  /// Whether the snap runtime already got the sample that [onGaze] is delivering (set by [onPointerMove]).
  bool _snapFedByPointer = false;

  /// A throwing snap step (a broken element, a throwing settings read) must never break gaze handling.
  void _guardSnap(void Function() step) {
    try {
      step();
    } catch (error, stackTrace) {
      _noteElementError(null, 'snap', error, stackTrace);
    }
  }

  /// Internal: the registered non-pointer elements, for the snap runtime.
  Iterable<GazeElementData> get registeredElements => _registeredGazeViews;

  /// Internal: whether [element] is a gaze-interactive selectable (see [_isGazeInteractive]).
  bool isGazeInteractive(GazeElementData element) => _isGazeInteractive(element);

  /// Internal: the gaze hit rect of [element] with the given visual [bounds]: the bounds grown by the `gazeHitInsets` of the element's widget.
  Rect gazeHitRect(GazeElementData element, Rect bounds) {
    final widget = element.key.currentContext?.widget;
    return widget is GazeTarget ? widget.properties.gazeHitInsets.inflateRect(bounds) : bounds;
  }

  /// Internal: reports an element error rate-limited, see [onDiagnostic].
  void reportElementError(GazeElementData? element, String phase, Object error, StackTrace stackTrace) => _noteElementError(element, phase, error, stackTrace);

  /// Internal endpoint
  /// DO NOT USE
  // TODO(krjw): Change it!!!
  void onPointerMove(Offset position, Size size) {
    final active = ref.read(activeStateProvider);
    if (!active) return;
    _refreshBoundsWhileAnimating();
    final rect = Rect.fromCenter(center: position, width: size.width, height: size.height);
    // Keep this every frame — it drives gaze-scroll, which relies on the rect changing.
    ref.read(currentRectStateProvider.notifier).set(rect);

    // The snap engine needs every sample (switch hysteresis, dwell clock), so it runs before the sweep's movement gate.
    _snapFedByPointer = true;
    if (_snapActive.value) _guardSnap(() => _snap.onGaze(position));

    // Gate ONLY the expensive 50-element sweep.
    final last = _lastSweepPosition;
    if (last != null && (position - last).distanceSquared < _sweepThresholdSq && _sweepAge.elapsedMilliseconds < _sweepMaxAgeMs) return;
    _lastSweepPosition = position;
    _sweepAge.reset();

    if (_currentGazePointerView != null) {
      final currentRoute = ref.read(currentRouteStateProvider);
      _currentGazeViews = _getNewListOfActiveGazeElements(
        ref: ref,
        // gaze pointer is a circle with border radius of half the width/height
        gazePointer: GazeShape(rect: rect, borderRadius: BorderRadius.circular(size.width / 2)),
        currentElements: _currentGazeViews,
        registeredElements: _registeredGazeViews,
        currentGazePointer: _currentGazePointerView!,
        currentRoute: currentRoute,
        predicate: predicate,
      );
    }
  }

  List<GazeElementData> _getNewListOfActiveGazeElements({
    required WidgetRef ref,
    required GazeShape gazePointer,
    required List<GazeElementData> currentElements,
    required List<GazeElementData> registeredElements,
    required GazeElementData currentGazePointer,
    required String currentRoute,
    PredicateReturnState Function(GazeShape element, GazeShape gazePointer, String elementRoute, String currentRoute)? predicate,
  }) {
    // Re-evaluate every registered element against the current gaze pointer in a
    // single pass and collect everything currently looked at.
    //
    // While the snap runtime is active (see snapActive) it owns the gaze-INTERACTIVE
    // selectables: the sweep does not enter them. Without it (an external driver
    // snaps) the one overlapping the gaze pointer the most is entered, the others
    // are not. Re-evaluated every sample, so it follows the gaze with no dead-zone.
    //
    // Non-interactive selectables cannot activate, so they must never compete for
    // (and thereby starve) the dwell; they are entered freely, exactly like non-
    // selectable elements (e.g. scrollables). This is why a lone interactive
    // button keeps working even when a hidden/disabled selectable overlaps it.
    //
    // Every element is evaluated in its own try/catch: one element that throws (unlaid-out ancestors, a throwing predicate/callback) is treated
    // as not looked at and must never abort the sweep for all the others.
    _sweepRegistered = registeredElements.length;
    _sweepFiltered = 0;
    _sweepNullBounds = 0;
    _sweepErrors = 0;
    _sweepReachable = 0;
    final lookedAt = <GazeElementData>[];
    double bestOverlap = -1;
    GazeElementData? winner;
    final snapOwnsSelectables = _snapActive.value;
    for (final element in registeredElements) {
      try {
        _elementMeasured = false;
        // While the snap runtime is active it owns every gaze-interactive selectable: the sweep only measures it (reachability diagnostics) but never
        // enters it.
        final snapOwned = snapOwnsSelectables && element.type == GazeElementType.selectable && _isGazeInteractive(element);
        final looked = _determineIfGazeElementIsLookedAt(
          ref: ref,
          gazePointer: gazePointer,
          element: element,
          currentGazePointer: currentGazePointer,
          currentRoute: currentRoute,
          predicate: predicate,
          evaluateHit: !snapOwned,
        );
        if (_elementMeasured) _sweepReachable++;
        if (!looked) continue;
        if (element.type != GazeElementType.selectable || !_isGazeInteractive(element)) {
          lookedAt.add(element);
          continue;
        }
        final overlap = _gazePointerOverlapArea(element, gazePointer.rect);
        final isCurrent = currentElements.any((current) => current.key == element.key);
        // Strict `>` keeps the currently dwelling button on ties, avoiding flicker
        // when two buttons overlap the pointer equally.
        if (overlap > bestOverlap || (overlap == bestOverlap && isCurrent)) {
          bestOverlap = overlap;
          winner = element;
        }
      } catch (error, stackTrace) {
        _noteElementError(element, 'hit-test', error, stackTrace);
      }
    }
    if (winner != null) lookedAt.add(winner);

    // Leave everything that is active but no longer in the looked-at set --
    // including an interactive selectable that just lost the dwell to one with
    // greater overlap.
    // A selectable entered while non-interactive that has become interactive is
    // left here too, so the enter below starts its dwell.
    currentElements.removeWhere((element) {
      final stillLookedAt = lookedAt.any((looked) => looked.key == element.key);
      final becameInteractive = _enteredNonInteractive.contains(element.key) && _isGazeInteractive(element);
      if (stillLookedAt && !becameInteractive) return false;
      try {
        element.onGazeLeave?.call();
      } catch (error, stackTrace) {
        _noteElementError(element, 'onGazeLeave', error, stackTrace);
      }
      _enteredNonInteractive.remove(element.key);
      return true;
    });
    // Enter everything newly looked at.
    for (final element in lookedAt) {
      if (currentElements.any((current) => current.key == element.key)) continue;
      try {
        element.onGazeEnter?.call();
      } catch (error, stackTrace) {
        _noteElementError(element, 'onGazeEnter', error, stackTrace);
      }
      currentElements.add(element);
      if (element.type == GazeElementType.selectable && !_isGazeInteractive(element)) _enteredNonInteractive.add(element.key);
    }
    _trackReachability(currentRoute, registeredElements);
    return currentElements;
  }

  // Per-sweep counters of the hit-test sweep (reset at the start of every sweep; plain ints, no allocation).
  int _sweepRegistered = 0;
  int _sweepFiltered = 0;
  int _sweepNullBounds = 0;
  int _sweepErrors = 0;
  int _sweepReachable = 0;

  /// Set by [_determineIfGazeElementIsLookedAt] once the element passed the route filter and its bounds are known; read by the sweep loop
  /// after the call returned without throwing to count the element as reachable.
  bool _elementMeasured = false;

  // Element error reporting, per window of [_errorReportIntervalMs]: the first error of an element key not seen before is reported (with error +
  // stack trace) while the window has room for it ([_maxNewKeyReportsPerWindow] - a whole broken subtree must not log one stack trace per element
  // on every page change), a repeated error only as the first report of a window. Everything else is counted and carried by the next report.
  static const int _errorReportIntervalMs = 10000;
  static const int _maxNewKeyReportsPerWindow = 3;
  static const int _maxTrackedErrorKeys = 200;
  final Set<GlobalKey> _erroredKeys = {};
  int _errorWindowStartMs = -1;
  int _reportsInErrorWindow = 0;
  int _suppressedErrors = 0;

  // Unreachable episode: consecutive sweeps with >= 1 registered element but none reachable (route-filtered, no bounds or throwing).
  static const int _episodeReportAfterMs = 3000;
  static const int _episodeMinReportGapMs = 60000;
  // Sweeps only run while gaze arrives: a longer pause between two unreachable sweeps (gaze idle) restarts the episode instead of counting as
  // one long outage.
  static const int _episodeMaxSweepGapMs = 1500;
  int _episodeStartMs = -1;
  int _episodeLastSweepMs = -1;
  bool _episodeReported = false;
  int _lastEpisodeReportMs = -1;

  void _emitDiagnostic(String message, {Object? error, StackTrace? stackTrace}) {
    final callback = onDiagnostic;
    if (callback == null) {
      logger?.w(message, error: error, stackTrace: stackTrace);
      return;
    }
    try {
      callback(message, error: error, stackTrace: stackTrace);
    } catch (_) {
      // A throwing diagnostics sink must never break gaze handling.
    }
  }

  /// Records an error thrown by [element] (or its callback) during gaze handling and reports it rate-limited. [element] may be null.
  void _noteElementError(GazeElementData? element, String phase, Object error, StackTrace stackTrace) {
    _sweepErrors++;
    final now = diagnosticNowMs();
    final key = element?.key;
    final isNew = key != null && _erroredKeys.add(key);
    if (_erroredKeys.length > _maxTrackedErrorKeys) _erroredKeys.clear();
    if (_errorWindowStartMs < 0 || now - _errorWindowStartMs >= _errorReportIntervalMs) {
      _errorWindowStartMs = now;
      _reportsInErrorWindow = 0;
    }
    if (_reportsInErrorWindow >= (isNew ? _maxNewKeyReportsPerWindow : 1)) {
      _suppressedErrors++;
      return;
    }
    _reportsInErrorWindow++;
    final suppressed = _suppressedErrors;
    _suppressedErrors = 0;
    _emitDiagnostic(
      'GazeInteractive: element error in $phase (type ${element?.type.name}, route ${element?.route}, treated as not looked at)'
      '${suppressed > 0 ? ', $suppressed further errors suppressed since the last report' : ''}',
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Ends of a sweep: tracks "gaze arrives but no element is reachable" episodes (see [onDiagnostic]). Cheap: integer compares only, strings are
  /// built when something is reported.
  void _trackReachability(String currentRoute, List<GazeElementData> registeredElements) {
    if (_sweepRegistered == 0) {
      // Nothing registered = nothing to reach: not the failure this detects.
      _episodeStartMs = -1;
      _episodeReported = false;
      return;
    }
    final now = diagnosticNowMs();
    if (_sweepReachable > 0) {
      if (_episodeStartMs >= 0 && _episodeReported) {
        _emitDiagnostic('GazeInteractive: gaze elements reachable again after ${((now - _episodeStartMs) / 1000).toStringAsFixed(1)} s (route $currentRoute)');
      }
      _episodeStartMs = -1;
      _episodeReported = false;
      return;
    }
    if (_episodeStartMs < 0 || now - _episodeLastSweepMs > _episodeMaxSweepGapMs) {
      _episodeStartMs = now;
      _episodeReported = false;
    }
    _episodeLastSweepMs = now;
    if (_episodeReported || now - _episodeStartMs < _episodeReportAfterMs) return;
    if (_lastEpisodeReportMs >= 0 && now - _lastEpisodeReportMs < _episodeMinReportGapMs) return;
    _episodeReported = true;
    _lastEpisodeReportMs = now;
    final routes = <String?>{};
    for (final element in registeredElements) {
      routes.add(element.route);
      if (routes.length >= 10) break;
    }
    _emitDiagnostic(
      'GazeInteractive: gaze arrives but no element is reachable for ${((now - _episodeStartMs) / 1000).toStringAsFixed(1)} s '
      '(currentRoute $currentRoute, registered $_sweepRegistered, filtered by route $_sweepFiltered, no bounds $_sweepNullBounds, '
      'errors $_sweepErrors, element routes ${routes.toList()})',
    );
  }

  /// Whether [element] is currently a gaze-interactive selectable. Read live from
  /// the widget (like the border radius in [_determineIfGazeElementIsLookedAt]) so
  /// a button that toggles interactivity (shown/hidden, enabled/disabled) is never
  /// judged on a value cached at registration time. Defaults to `true` when the
  /// widget is not a [GazeTarget] or its context is not yet available.
  static bool _isGazeInteractive(GazeElementData element) {
    final widget = element.key.currentContext?.widget;
    return widget is! GazeTarget || widget.properties.gazeInteractive;
  }

  /// Area (logical px²) of the overlap between [element]'s bounds and the gaze
  /// pointer rect. Used to pick which of several overlapping interactive
  /// selectables wins the dwell, so only one gaze button activates at a time.
  static double _gazePointerOverlapArea(GazeElementData element, Rect gazePointerRect) {
    final elementRect = _gazeHitShape(element)?.rect;
    if (elementRect == null) return 0;
    final intersection = elementRect.intersect(gazePointerRect);
    if (intersection.width <= 0 || intersection.height <= 0) return 0;
    return intersection.width * intersection.height;
  }

  /// The shape that counts as [element]'s gaze hit area, or null when its bounds are not known yet. Single source of truth for all gaze
  /// decisions (default check, custom predicate, winner selection). For a [GazeTarget] it is the element's bounds
  /// grown by `gazeHitInsets` with `gazeHitBorderRadius ?? borderRadius`; any other element uses its plain bounds without rounding.
  /// Bounds are the cached ones kept fresh by GazeBoundsReporter, falling back to recomputing them if not yet measured.
  static GazeShape? _gazeHitShape(GazeElementData element) {
    final bounds = element.cachedBounds ?? element.key.globalPaintBounds;
    if (bounds == null) return null;
    final widget = element.key.currentContext?.widget;
    if (widget is! GazeTarget) return GazeShape(rect: bounds);
    final properties = widget.properties;
    return GazeShape(rect: properties.gazeHitInsets.inflateRect(bounds), borderRadius: properties.gazeHitBorderRadius ?? properties.borderRadius);
  }

  bool _determineIfGazeElementIsLookedAt({
    required WidgetRef ref,
    required GazeShape gazePointer,
    required GazeElementData element,
    required GazeElementData currentGazePointer,
    required String currentRoute,
    PredicateReturnState Function(GazeShape element, GazeShape gazePointer, String itemRoute, String currentRoute)? predicate,
    bool evaluateHit = true,
  }) {
    // Cheapest check first: the route filter needs no RenderObject, so an element on another route never gets measured (and never throws).
    final filter = routeFilter;
    if (filter != null && !filter(element.route, currentRoute)) {
      _sweepFiltered++;
      return false;
    }
    // Hit rect and border radius of the element (grown by the gaze hit insets for a Gaze Button => GazeTarget).
    final hitShape = _gazeHitShape(element);
    PredicateReturnState predicateState = PredicateReturnState.none;
    // Check if bounds and context exist
    if (hitShape == null) {
      _sweepNullBounds++;
      return false;
    }
    final elementRect = hitShape.rect;
    _elementMeasured = true;
    if (!evaluateHit) return false;
    // Check in case of supplied custom predicate
    if (predicate != null) {
      predicateState = predicate(hitShape, gazePointer, element.route!, currentRoute);
      switch (predicateState) {
        case PredicateReturnState.gaze:
          return true;
        case PredicateReturnState.none:
          return false;
      }
    }
    if (_checkForGaze(ref, elementRect, gazePointer.rect, element.route!, currentRoute)) {
      return true;
    }
    return false;
  }

  /// Check if the route is the current one and if the rect of the gaze pointer overlaps the bounds of the element
  /// This should be enough in most cases, Beware full screen dialogs and multiple navigators
  static bool _checkForGaze(WidgetRef ref, Rect elementRect, Rect gazePointerRect, String elementRoute, String currentRoute) {
    if (elementRoute == currentRoute && elementRect.contains(gazePointerRect.center)) return true;
    return false;
  }
}

@Riverpod(keepAlive: true)
class GazePointerAlwaysVisible extends _$GazePointerAlwaysVisible {
  @override
  bool build() => kDebugMode;

  void toggle() {
    state = !state;
    if (kDebugMode) state = true;
  }
}

@Riverpod(keepAlive: true)
class GazePointerHistoryNumber extends _$GazePointerHistoryNumber {
  @override
  int build() => 50;

  // ignore: use_setters_to_change_properties
  void set(int limit) => state = limit;
}

enum PredicateReturnState { gaze, none }

@riverpod
class KeyboardSpeechToTextIsListening extends _$KeyboardSpeechToTextIsListening {
  @override
  bool build() => false;

  void listen() => state = true;

  void dismiss() => state = false;
}

@Riverpod(keepAlive: true)
class KeyboardSpeechToTextAvailable extends _$KeyboardSpeechToTextAvailable {
  @override
  AsyncValue<bool?> build() {
    init();
    return const AsyncValue.data(null);
  }

  Future<void> init() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async => ref.read(keyboardSpeechToTextProvider.notifier).init());
  }
}

class KeyboardTextFieldStatus {
  KeyboardTextFieldStatus({this.before = '', this.after = '', required this.cursor});
  final String before;
  final String after;
  final int cursor;
}

@riverpod
class KeyboardSpeechToTextStatus extends _$KeyboardSpeechToTextStatus {
  @override
  KeyboardTextFieldStatus? build() => null;
  KeyboardTextFieldStatus? get status => state;
  set status(KeyboardTextFieldStatus? status) => state = status;
}

@Riverpod(keepAlive: true)
class KeyboardSpeechToTextLocales extends _$KeyboardSpeechToTextLocales {
  @override
  AsyncValue<List<LocaleName>> build() {
    _locales();
    return const AsyncValue.loading();
  }

  Future<void> _locales() async {
    state = const AsyncValue.loading();
    final speechToText = ref.watch(keyboardSpeechToTextProvider);
    state = await AsyncValue.guard(() async => speechToText.locales());
  }
}

@Riverpod(keepAlive: true)
class KeyboardSpeechToTextLocale extends _$KeyboardSpeechToTextLocale {
  @override
  String build() => Platform.localeName.replaceAll('_', '-');

  String get locale => state;
  set locale(String value) => state = value;
}

/// Plays the configured button click sound (volume / type from [gazeInteractiveProvider]).
///
/// Plain function instead of a provider so the button press path does not create (and dispose) an auto-dispose provider per press.
/// [read] is `ref.read` of a `WidgetRef`, `Ref` or `ProviderContainer` (all share the same shape).
Future<void> maybePlayButtonClickSound(T Function<T>(ProviderListenable<T> provider) read, {bool defaultVolume = false}) async {
  final gaze = read(gazeInteractiveProvider);
  final volume = SoundVolume.getByNumber(read(gaze.clickSoundVolume));
  final type = SoundType.getByName(read(gaze.clickSoundType));
  await SoundPlayerUtil.playClickSound(defaultVolume ? SoundVolume.getDefault() : volume, type);
}

/// Provider flavour of [maybePlayButtonClickSound], awaitable by host apps (e.g. to preview the sound in settings).
@riverpod
Future<void> buttonMaybePlaySound(Ref ref, {bool defaultVolume = false}) async {
  await maybePlayButtonClickSound(ref.read, defaultVolume: defaultVolume);
}

@Riverpod(keepAlive: true)
class KeyboardSpeechToText extends _$KeyboardSpeechToText {
  @override
  SpeechToText build() {
    final speech = SpeechToText();
    // Stop dictation when the provider is torn down. Use the captured instance
    // rather than `state`: reading a provider's state inside onDispose trips a
    // Riverpod lifecycle assertion (providers must not be touched during disposal).
    ref.onDispose(speech.stop);
    return speech;
  }

  Future<bool> init() async {
    // initialize
    final initialized = await state.initialize(onStatus: (val) => debugPrint('onStatus: $val'), onError: (val) => debugPrint('onError: $val'));
    if (!ref.mounted) return false;
    // check current locale
    final currentLocale = ref.read(keyboardSpeechToTextLocaleProvider);
    final locales = await state.locales();
    if (!ref.mounted) return false;
    final available = locales.any((locale) => locale.localeId == (currentLocale == 'en-UK' ? 'en-GB' : currentLocale));
    return initialized && available;
  }

  Future<List<LocaleName>> locales() async => state.locales();

  Future<void> stop() async {
    ref.read(keyboardSpeechToTextIsListeningProvider.notifier).dismiss();
    await state.stop();
    if (!ref.mounted) return;
  }

  Future<void> listen({required TextEditingController controller}) async {
    final locale = ref.read(keyboardSpeechToTextLocaleProvider);
    await state.listen(
      localeId: locale,
      listenOptions: SpeechListenOptions(listenMode: ListenMode.dictation, autoPunctuation: true, cancelOnError: true),
      onResult: (result) {
        if (!ref.mounted) return;
        final status = ref.read(keyboardSpeechToTextStatusProvider);
        if (status == null) return;
        if (status.cursor == -1) {
          controller.text = '';
          return;
        }
        controller
          ..text = controller.text = status.before + result.recognizedWords + status.after
          ..selection = TextSelection.fromPosition(TextPosition(offset: status.before.length + result.recognizedWords.length));
      },
    );
  }
}
