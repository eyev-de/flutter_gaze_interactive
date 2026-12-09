//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/gaze_platform.dart';
import '../core/gaze_simple_notifiers.dart';
import 'keys/gaze_key_type.enum.dart';
import 'layouts/gaze_keyboard_language.enum.dart';
import 'layouts/gaze_keyboard_platform_type.enum.dart';
import 'layouts/gaze_keyboard_type.enum.dart';
import 'text/text_editing_controller_notifier.dart';

/// Configuration and runtime state of one keyboard: the text controller, the feature switches, the host callbacks and the per-keyboard toggle providers.
class GazeKeyboardState {
  /// Creates the state; [language] defaults to [GazeKeyboardLanguage.system] and the platform type to the running platform.
  GazeKeyboardState({
    required this.controller,
    this.undoHistoryController,
    this.node,
    required this.route,
    this.placeholder = '',
    this.withCtrl = true,
    this.withAlt = true,
    this.withNumbers = true,
    this.type = GazeKeyboardType.extended,
    GazeKeyboardLanguage? language,
    this.onMoveCursorDown,
    this.onMoveCursorUp,
    this.onTabClose,
    this.onKey,
    GazeKeyboardPlatformType? selectedKeyboardPlatformType,
    this.inputFormatters = const [],
    this.validationView,
    this.headerView,
    this.submitIcon = Icons.check,
    this.submitLabel,
    this.mailCompletions = defaultMailCompletions,
  }) : language = language ?? GazeKeyboardLanguage.system,
       keyboardPlatformType = selectedKeyboardPlatformType ?? getPlatformFromSystem();

  /// The controller holding the entered text; every key edit goes through it.
  final TextEditingController controller;

  /// Undo history of the text field, driving the undo and redo buttons; none disables them.
  final UndoHistoryController? undoHistoryController;

  /// Focus node of the text field, when the host provides one.
  FocusNode? node;

  /// The route the keyboard's gaze targets belong to.
  final String route;

  /// Hint text shown while the text field is empty.
  final String placeholder;

  /// Whether the ctrl key is offered.
  final bool withCtrl;

  /// Whether the alt key is offered.
  final bool withAlt;

  /// Whether the number row is offered.
  final bool withNumbers;

  /// The kind of text the keyboard edits; it picks the layout variant (for example email).
  final GazeKeyboardType type;

  /// The layout language; may change while the keyboard is open.
  GazeKeyboardLanguage language;

  /// Called for every edit with the typed or deleted text in `data` and the kind of key in `type`.
  void Function({String? data, required GazeKeyType type})? onKey;

  /// Called when the move-down cursor button is pressed; `selecting` is true while a selection is being extended.
  void Function({bool selecting})? onMoveCursorDown;

  /// Called when the move-up cursor button is pressed; `selecting` is true while a selection is being extended.
  void Function({bool selecting})? onMoveCursorUp;

  /// Called when the keyboard is closed by its close key; the host pops the dialog there.
  void Function(BuildContext)? onTabClose;

  /// Whether the mobile or the desktop layout variant is used.
  GazeKeyboardPlatformType keyboardPlatformType;

  /// The keyboard platform type of the running platform: mobile on iOS and Android, else desktop.
  static GazeKeyboardPlatformType getPlatformFromSystem() => GazePlatform.isMobile ? GazeKeyboardPlatformType.mobile : GazeKeyboardPlatformType.desktop;

  /// The mail completions of a [GazeKeyboardType.email] keyboard when the host passes none.
  static const defaultMailCompletions = ['@gmail.com', '@icloud.com', '@outlook.com', '@yahoo.com'];

  /// Whether shift is active for the next key.
  final shiftStateProvider = NotifierProvider<GazeBoolNotifier, bool>(() => GazeBoolNotifier(false));

  /// Whether caps lock is active.
  final capsLockStateProvider = NotifierProvider<GazeBoolNotifier, bool>(() => GazeBoolNotifier(false));

  /// Whether alt (alt gr) is active for the next key.
  final altStateProvider = NotifierProvider<GazeBoolNotifier, bool>(() => GazeBoolNotifier(false));

  /// IOS specific button, letters or signs (numbers and special characters)
  final signsStateProvider = NotifierProvider<GazeBoolNotifier, bool>(() => GazeBoolNotifier(false));

  /// Whether ctrl is active for the next key.
  final ctrlStateProvider = NotifierProvider<GazeBoolNotifier, bool>(() => GazeBoolNotifier(false));

  /// Whether the selection mode is on, so the cursor buttons extend a selection.
  final selectingStateProvider = NotifierProvider<GazeBoolNotifier, bool>(() => GazeBoolNotifier(false));

  /// Whether the current selection is a whole word picked by the selection mode.
  final selectingWordStateProvider = NotifierProvider<GazeBoolNotifier, bool>(() => GazeBoolNotifier(false));

  /// Whether the keys and utility buttons are disabled, for example while speech input is running.
  final disableStateProvider = NotifierProvider<GazeBoolNotifier, bool>(() => GazeBoolNotifier(false));

  /// The current text of [controller]; one provider per keyboard, shared by every widget that enables or disables itself by the text.
  late final controllerTextProvider = NotifierProvider.autoDispose<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: controller),
  );

  /// Whether [undoHistoryController] has an edit to undo; always false without one.
  late final canUndoProvider = NotifierProvider.autoDispose<UndoHistoryControllerNotifier, bool>(
    () => UndoHistoryControllerNotifier(controller: undoHistoryController),
  );

  /// Whether [undoHistoryController] has an edit to redo; always false without one.
  late final canRedoProvider = NotifierProvider.autoDispose<RedoHistoryControllerNotifier, bool>(
    () => RedoHistoryControllerNotifier(controller: undoHistoryController),
  );

  /// Input formatters applied to every edit of the text.
  final List<TextInputFormatter> inputFormatters;

  /// Validation widget for the entered text - centered directly below the text field
  final Widget? validationView;

  /// App-provided widget shown in the otherwise empty area ABOVE the text field (e.g. the message being answered on a
  /// messaging compose page). Bottom-aligned onto the text row; it gets the space the top spacer had, so the keyboard's own
  /// rows never move because of it.
  final Widget? headerView;

  /// The icon of the submit button (top left, two keys wide). The check mark by default - it means "done with this field"
  /// everywhere in the app. A messaging compose page passes a send icon, because there that button hands the text to the
  /// chat rather than closing a field.
  final IconData submitIcon;

  /// Label shown next to the submit icon; null (the default) renders the icon alone. A check mark already means "done"
  /// to everyone, so only the scenarios where the button does something more specific than closing the field spell it
  /// out - "Send", "Comment" (user decision 2026-09-14). Passed in already translated: this package has no localization.
  final String? submitLabel;

  /// The completions (such as `@gmail.com`) offered above the keys of a [GazeKeyboardType.email] keyboard; the host decides which, for example by region.
  final List<String> mailCompletions;

  /// Replaces the keys grid with an app-provided view while non-null (e.g. an emoji keyboard) - same box, same height:
  /// everything above (text field, utility row, validation view) stays exactly where it is. Swappable at runtime.
  final ValueNotifier<Widget?> keysOverride = ValueNotifier<Widget?>(null);
}
