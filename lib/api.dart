//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

library gaze_interactive;

export 'src/context.dart' show GazeContext;
export 'src/core/constants.dart'
    show
        gazeInteractiveDefaultClickSoundType,
        gazeInteractiveDefaultClickSoundVolume,
        gazeInteractiveDefaultDuration,
        gazeInteractiveDefaultFixationRadius,
        gazeInteractiveDefaultKeyboardFontSize,
        gazeInteractiveDefaultKeyboardIconSize,
        gazeInteractiveDefaultKeyboardUtilityFontSize,
        gazeInteractiveDefaultKeyboardUtilityIconSize,
        gazeInteractiveDefaultPointerColorPassive,
        gazeInteractiveDefaultPointerOpacity,
        gazeInteractiveDefaultPointerSize,
        gazeInteractiveDefaultRecoverTime,
        gazeInteractiveDefaultReselectionAcceleration,
        gazeInteractiveDefaultScrollFactor,
        gazeInteractiveKeyboardSizeAuto,
        gazeInteractiveMaxDuration,
        gazeInteractiveMaxKeyboardFontSize,
        gazeInteractiveMaxKeyboardIconSize,
        gazeInteractiveMaxKeyboardUtilityFontSize,
        gazeInteractiveMaxKeyboardUtilityIconSize,
        gazeInteractiveMaxPointerSize,
        gazeInteractiveMaxRecoverTime,
        gazeInteractiveMaxScrollFactor,
        gazeInteractiveMinDuration,
        gazeInteractiveMinKeyboardFontSize,
        gazeInteractiveMinKeyboardIconSize,
        gazeInteractiveMinKeyboardUtilityFontSize,
        gazeInteractiveMinKeyboardUtilityIconSize,
        gazeInteractiveMinPointerSize,
        gazeInteractiveMinRecoverTime,
        gazeInteractiveMinScrollFactor;
export 'src/core/dwell_group.dart' show GazeDwellGroup;
export 'src/core/element_data.dart' show GazeElementData, GazePointerData;
export 'src/core/element_type.dart' show GazeElementType;
export 'src/core/extensions.dart' show TextEditingControllerExtension;
export 'src/core/gaze_pointer_style.dart' show GazePointerStyle;
export 'src/core/scroll_direction.dart' show GazeScrollDirection;
export 'src/core/simple_notifiers.dart' show BoolNotifier, SimpleNotifier;
export 'src/core/sound_type.enum.dart' show SoundType;
export 'src/core/sound_volume.enum.dart' show SoundVolume;
export 'src/core/text_part_style_controller.dart' show StyleableTextFieldController, TextPartStyleDefinition, TextPartStyleDefinitions;
export 'src/gaze_interactive_provider.dart' show gazeInteractiveProvider;
export 'src/gaze_interactive_state.dart' show GazeInteractiveState;
export 'src/l10n/gaze_strings.dart' show GazeStrings;
export 'src/l10n/gaze_strings_scope.dart' show GazeStringsScope;
export 'src/services/audioplayers_gaze_sound_player.dart' show AudioplayersGazeSoundPlayer;
export 'src/services/click_sound.provider.dart' show buttonMaybePlaySoundProvider;
export 'src/services/gaze_sound_player.dart' show GazeSoundPlayer;
export 'src/services/gaze_speech_input.dart' show GazeSpeechInput;
export 'src/services/gaze_speech_locale.dart' show GazeSpeechLocale, GazeSpeechLocaleListExtension;
export 'src/services/speech_to_text_gaze_speech_input.dart' show SpeechToTextGazeSpeechInput;
export 'src/settings/gaze_settings.dart' show GazeSettings;
export 'src/settings/gaze_settings_controller.dart' show GazeSettingsController;
export 'src/settings/gaze_settings_notifier.dart' show GazeSettingsNotifier;
export 'src/settings/gaze_settings_store.dart' show GazeSettingsStore;
export 'src/settings/in_memory_settings_store.dart' show InMemoryGazeSettingsStore;
export 'src/settings/shared_preferences_settings_store.dart' show SharedPreferencesGazeSettingsStore;
export 'src/snap/gaze_snap_engine.dart' show GazeSnapConfig, GazeSnapEngine, GazeSnapUpdate;
export 'src/snap/gaze_snap_geometry.dart' show distanceToRectEdge, rectIntersectionOverUnion;
export 'src/snap/gaze_snap_rearm.dart' show GazeSnapFire, gazeLeftSnapFire, isSameSnapSpot, snapDwellStartMs;
export 'src/snap/gaze_snap_resolver.dart' show GazeSnapCandidate, GazeSnapResolver, RectSnapResolver;
export 'src/snap/gaze_snap_target.dart' show GazeSnapTarget;
export 'src/snap/gaze_snap_view_state.dart' show GazeSnapViewState;
export 'src/theme/gaze_theme.dart' show GazeTheme;
export 'src/widgets/button/button.dart' show GazeButton, GazeButtonProperties, GazeButtonTapTypes;
export 'src/widgets/date_picker/date_picker.dart' show GazeDatePicker;
export 'src/widgets/keyboard/keyboard.dart' show GazeKeyboard, GazeKeyboardWidget;
export 'src/widgets/keyboard/keyboard_hardware_keys.dart' show GazeKeyboardHardwareKeys;
export 'src/widgets/keyboard/keyboard_key.dart' show GazeKey, GazeKeyboardKeySizing;
export 'src/widgets/keyboard/keyboard_key_type.enum.dart' show GazeKeyType;
export 'src/widgets/keyboard/keyboard_state.dart' show GazeKeyboardState;
export 'src/widgets/keyboard/keyboard_text.dart' show GazeKeyboardTextWidget;
export 'src/widgets/keyboard/keyboard_utility_buttons.dart' show GazeKeyboardUtilityButtons, GazeKeyboardUtilityBaseButton, GazeKeyboardUtilityButton;
export 'src/widgets/keyboard/keyboards.dart' show Language, Keyboards, KeyboardType, KeyboardPlatformType;
export 'src/widgets/keyboard/scroll_calculator.dart' show ScrollCalculator;
export 'src/widgets/keyboard/speech/keyboard_speech_locale.provider.dart'
    show keyboardSpeechToTextAvailableProvider, keyboardSpeechToTextLocaleProvider, keyboardSpeechToTextLocalesProvider;
export 'src/widgets/keyboard/speech/keyboard_speech_session.provider.dart' show keyboardSpeechToTextProvider;
export 'src/widgets/keyboard/utility_buttons/copy.button.dart' show CopyButton;
export 'src/widgets/keyboard/utility_buttons/cut.button.dart' show CutButton;
export 'src/widgets/keyboard/utility_buttons/delete.button.dart' show DeleteButton;
export 'src/widgets/keyboard/utility_buttons/delete_all.button.dart' show DeleteAllButton;
export 'src/widgets/keyboard/utility_buttons/delete_word.button.dart' show DeleteWordButton;
export 'src/widgets/keyboard/utility_buttons/microphone.button.dart' show MicrophoneButton;
export 'src/widgets/keyboard/utility_buttons/move_cursor_down.button.dart' show MoveCursorDownButton;
export 'src/widgets/keyboard/utility_buttons/move_cursor_left.button.dart' show MoveCursorLeftButton;
export 'src/widgets/keyboard/utility_buttons/move_cursor_right.button.dart' show MoveCursorRightButton;
export 'src/widgets/keyboard/utility_buttons/move_cursor_up.button.dart' show MoveCursorUpButton;
export 'src/widgets/keyboard/utility_buttons/paste.button.dart' show PasteButton;
export 'src/widgets/keyboard/utility_buttons/redo.button.dart' show RedoButton;
export 'src/widgets/keyboard/utility_buttons/select.button.dart' show SelectButton;
export 'src/widgets/keyboard/utility_buttons/undo.button.dart' show UndoButton;
export 'src/widgets/pointer/pointer_state.model.dart' show GazePointerState;
export 'src/widgets/pointer/pointer_type.enum.dart' show GazePointerType;
export 'src/widgets/pointer/view/pointer_view.dart' show GazePointerView;
export 'src/widgets/pointer/view/pointer_visibility.provider.dart' show gazePointerAlwaysVisibleProvider, gazePointerHistoryNumberProvider;
export 'src/widgets/radio_button.dart' show GazeRadioButton;
export 'src/widgets/scrollable/scrollable.dart' show GazeScrollable, GazeScrollableIndicatorSize;
export 'src/widgets/scrollable/scrollable_impl.dart' show GazeScrollableImpl, GazeScrollableIndicatorState;
export 'src/widgets/snap/gaze_pointer_ring.dart' show GazePointerCenterDot, GazePointerRing;
export 'src/widgets/snap/gaze_snap_highlight.dart' show GazeSnapHighlight;
export 'src/widgets/snap/snap_highlight_box.dart' show SnapHighlightBox, SnapMorph, snapHopDuration, snapMorphDuration, snapMorphEased;
export 'src/widgets/switch_button/switch_button.dart' show GazeSwitchButton, GazeSwitchButtonProperties;
export 'src/widgets/switch_button/switch_button_state.model.dart' show GazeSwitchButtonState;
export 'src/widgets/target/gaze_target.dart' show GazeTarget, GazeTargetProperties;
export 'src/widgets/text_field.dart' show GazeTextField, GazeTextFieldProperties;
export 'src/widgets/toggle_buttons/toggle_button.dart' show GazeToggleButtons, GazeToggleButton;
export 'src/widgets/view.dart' show GazeView;
