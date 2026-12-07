//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

/// Gaze-interactive widgets for any eye tracker: buttons, text field, keyboard, slider, scrollable and the snap-to-item runtime behind them.
///
/// Create a `GazeInteractiveState`, provide it with `GazeContext`, feed it with `GazeInteractiveState.onGaze` and draw a `GazePointerView`.
library gaze_interactive;

export 'src/context.dart' show GazeContext;
export 'src/core/constants.dart'
    show
        gazeInteractiveDefaultClickSoundType,
        gazeInteractiveDefaultClickSoundVolume,
        gazeInteractiveDefaultDuration,
        gazeInteractiveDefaultFixationRadius,
        gazeInteractiveDefaultPointerColorPassive,
        gazeInteractiveDefaultPointerOpacity,
        gazeInteractiveDefaultPointerSize,
        gazeInteractiveDefaultRecoverTime,
        gazeInteractiveDefaultReselectionAcceleration,
        gazeInteractiveDefaultScrollFactor,
        gazeInteractiveKeyboardSizeAuto,
        gazeInteractiveMaxDuration,
        gazeInteractiveMaxPointerSize,
        gazeInteractiveMaxRecoverTime,
        gazeInteractiveMaxScrollFactor,
        gazeInteractiveMinDuration,
        gazeInteractiveMinPointerSize,
        gazeInteractiveMinRecoverTime,
        gazeInteractiveMinScrollFactor;
export 'src/core/dwell_group.dart' show GazeDwellGroup;
export 'src/core/element_data.dart' show GazeElementData, GazePointerData;
export 'src/core/element_type.dart' show GazeElementType;
export 'src/core/gaze_pointer_style.dart' show GazePointerStyle;
export 'src/core/scroll_direction.dart' show GazeScrollDirection;
export 'src/core/simple_notifiers.dart' show BoolNotifier, SimpleNotifier;
export 'src/core/sound_type.enum.dart' show SoundType;
export 'src/core/sound_volume.enum.dart' show SoundVolume;
export 'src/core/text_part_style_controller.dart' show StyleableTextFieldController, TextPartStyleDefinition, TextPartStyleDefinitions;
export 'src/gaze_interactive_provider.dart' show gazeInteractiveProvider;
export 'src/gaze_interactive_state.dart' show GazeInteractiveState;
export 'src/keyboard/gaze_keyboard.dart' show GazeKeyboard;
export 'src/keyboard/gaze_keyboard_state.dart' show GazeKeyboardState;
export 'src/keyboard/gaze_keyboard_widget.dart' show GazeKeyboardWidget;
export 'src/keyboard/hardware_keys/gaze_keyboard_hardware_keys.dart' show GazeKeyboardHardwareKeys;
export 'src/keyboard/keys/gaze_key.dart' show GazeKey;
export 'src/keyboard/keys/gaze_key_type.enum.dart' show GazeKeyType;
export 'src/keyboard/layouts/keyboard_language.enum.dart' show Language;
export 'src/keyboard/layouts/keyboard_platform_type.enum.dart' show KeyboardPlatformType;
export 'src/keyboard/layouts/keyboard_type.enum.dart' show KeyboardType;
export 'src/keyboard/layouts/keyboards.dart' show Keyboards;
export 'src/keyboard/sizes/gaze_keyboard_computed_sizes.provider.dart'
    show
        gazeKeyboardComputedFontSizeProvider,
        gazeKeyboardComputedIconSizeProvider,
        gazeKeyboardComputedUtilityFontSizeProvider,
        gazeKeyboardComputedUtilityIconSizeProvider;
export 'src/keyboard/sizes/gaze_keyboard_key_sizing.dart' show GazeKeyboardKeySizing;
export 'src/keyboard/sizes/gaze_keyboard_size_constants.dart'
    show
        gazeInteractiveDefaultKeyboardFontSize,
        gazeInteractiveDefaultKeyboardIconSize,
        gazeInteractiveDefaultKeyboardUtilityFontSize,
        gazeInteractiveDefaultKeyboardUtilityIconSize,
        gazeInteractiveMaxKeyboardFontSize,
        gazeInteractiveMaxKeyboardIconSize,
        gazeInteractiveMaxKeyboardUtilityFontSize,
        gazeInteractiveMaxKeyboardUtilityIconSize,
        gazeInteractiveMinKeyboardFontSize,
        gazeInteractiveMinKeyboardIconSize,
        gazeInteractiveMinKeyboardUtilityFontSize,
        gazeInteractiveMinKeyboardUtilityIconSize;
export 'src/keyboard/sizes/gaze_keyboard_size_settings.provider.dart'
    show gazeKeyboardFontSizeProvider, gazeKeyboardIconSizeProvider, gazeKeyboardUtilityFontSizeProvider, gazeKeyboardUtilityIconSizeProvider;
export 'src/keyboard/speech/keyboard_speech_locale.provider.dart'
    show keyboardSpeechToTextAvailableProvider, keyboardSpeechToTextLocaleProvider, keyboardSpeechToTextLocalesProvider;
export 'src/keyboard/speech/keyboard_speech_session.provider.dart' show keyboardSpeechToTextProvider;
export 'src/keyboard/text/gaze_keyboard_text.dart' show GazeKeyboardTextWidget;
export 'src/keyboard/text/scroll_calculator.dart' show ScrollCalculator;
export 'src/keyboard/text/text_cursor.extension.dart' show GazeTextCursor;
export 'src/keyboard/text/text_edits.extension.dart' show TextEditingControllerExtension;
export 'src/keyboard/text/text_graphemes.extension.dart' show GazeTextGraphemes;
export 'src/keyboard/utility_buttons/copy.button.dart' show CopyButton;
export 'src/keyboard/utility_buttons/cut.button.dart' show CutButton;
export 'src/keyboard/utility_buttons/delete.button.dart' show DeleteButton;
export 'src/keyboard/utility_buttons/delete_all.button.dart' show DeleteAllButton;
export 'src/keyboard/utility_buttons/delete_word.button.dart' show DeleteWordButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_utility_base_button.dart' show GazeKeyboardUtilityBaseButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_utility_button.dart' show GazeKeyboardUtilityButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_utility_buttons.dart' show GazeKeyboardUtilityButtons;
export 'src/keyboard/utility_buttons/microphone.button.dart' show MicrophoneButton;
export 'src/keyboard/utility_buttons/move_cursor_down.button.dart' show MoveCursorDownButton;
export 'src/keyboard/utility_buttons/move_cursor_left.button.dart' show MoveCursorLeftButton;
export 'src/keyboard/utility_buttons/move_cursor_right.button.dart' show MoveCursorRightButton;
export 'src/keyboard/utility_buttons/move_cursor_up.button.dart' show MoveCursorUpButton;
export 'src/keyboard/utility_buttons/paste.button.dart' show PasteButton;
export 'src/keyboard/utility_buttons/redo.button.dart' show RedoButton;
export 'src/keyboard/utility_buttons/select.button.dart' show SelectButton;
export 'src/keyboard/utility_buttons/undo.button.dart' show UndoButton;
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
export 'src/widgets/pointer/pointer_state.model.dart' show GazePointerState;
export 'src/widgets/pointer/pointer_type.enum.dart' show GazePointerType;
export 'src/widgets/pointer/view/pointer_view.dart' show GazePointerView;
export 'src/widgets/pointer/view/pointer_visibility.provider.dart' show gazePointerAlwaysVisibleProvider, gazePointerHistoryNumberProvider;
export 'src/widgets/radio_button.dart' show GazeRadioButton;
export 'src/widgets/scrollable/scrollable.dart' show GazeScrollable, GazeScrollableIndicatorSize;
export 'src/widgets/scrollable/scrollable_impl.dart' show GazeScrollableImpl, GazeScrollableIndicatorState;
export 'src/widgets/slider/gaze_slider.dart' show GazeSlider, GazeSliderStepBuilder;
export 'src/widgets/slider/gaze_slider_sizes.dart' show GazeSliderSizes;
export 'src/widgets/slider/gaze_slider_step.dart' show GazeSliderStep;
export 'src/widgets/snap/gaze_pointer_ring.dart' show GazePointerCenterDot, GazePointerRing;
export 'src/widgets/snap/gaze_snap_highlight.dart' show GazeSnapHighlight;
export 'src/widgets/snap/snap_highlight_box.dart' show SnapHighlightBox, SnapMorph, snapHopDuration, snapMorphDuration, snapMorphEased;
export 'src/widgets/switch_button/switch_button.dart' show GazeSwitchButton, GazeSwitchButtonProperties;
export 'src/widgets/switch_button/switch_button_state.model.dart' show GazeSwitchButtonState;
export 'src/widgets/target/gaze_target.dart' show GazeTarget, GazeTargetProperties;
export 'src/widgets/text_field.dart' show GazeTextField, GazeTextFieldProperties;
export 'src/widgets/toggle_buttons/toggle_button.dart' show GazeToggleButtons, GazeToggleButton;
export 'src/widgets/view.dart' show GazeView;
