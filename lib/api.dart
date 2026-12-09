//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

/// Gaze-interactive widgets for any eye tracker: buttons, text field, keyboard, slider, scrollable and the snap-to-item runtime behind them.
///
/// Create a `GazeInteractiveState`, provide it with `GazeContext`, feed it with `GazeInteractiveState.onGaze` and draw a `GazePointerView`.
library gaze_interactive;

export 'src/core/constants.dart'
    show
        gazeInteractiveDefaultClickSoundVolume,
        gazeInteractiveDefaultDuration,
        gazeInteractiveDefaultPointerColorPassive,
        gazeInteractiveDefaultPointerOpacity,
        gazeInteractiveDefaultPointerSize,
        gazeInteractiveDefaultRecoverTime,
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
export 'src/core/gaze_click_sound_type.enum.dart' show GazeClickSoundType;
export 'src/core/gaze_click_sound_volume.enum.dart' show GazeClickSoundVolume;
export 'src/core/gaze_dwell_group.enum.dart' show GazeDwellGroup;
export 'src/core/gaze_element_data.dart' show GazeElementData, GazePointerData;
export 'src/core/gaze_element_type.enum.dart' show GazeElementType;
export 'src/core/gaze_pointer_style.dart' show GazePointerStyle;
export 'src/core/gaze_scroll_direction.enum.dart' show GazeScrollDirection;
export 'src/core/gaze_simple_notifiers.dart' show GazeBoolNotifier, GazeSimpleNotifier;
export 'src/core/gaze_styleable_text_field_controller.dart' show GazeStyleableTextFieldController, GazeTextPartStyleDefinition;
export 'src/gaze_context.dart' show GazeContext;
export 'src/gaze_interactive_provider.dart' show gazeInteractiveProvider;
export 'src/gaze_interactive_state.dart' show GazeInteractiveState;
export 'src/keyboard/gaze_keyboard.dart' show GazeKeyboard;
export 'src/keyboard/gaze_keyboard_state.dart' show GazeKeyboardState;
export 'src/keyboard/gaze_keyboard_widget.dart' show GazeKeyboardWidget;
export 'src/keyboard/keys/gaze_key.dart' show GazeKey;
export 'src/keyboard/keys/gaze_key_content.model.dart' show GazeKeyContent, GazeKeyIcon, GazeKeyLabel, GazeKeyText, GazeKeyVariants;
export 'src/keyboard/keys/gaze_key_type.enum.dart' show GazeKeyType;
export 'src/keyboard/layouts/gaze_keyboard_language.enum.dart' show GazeKeyboardLanguage;
export 'src/keyboard/layouts/gaze_keyboard_layouts.dart' show GazeKeyboardLayouts;
export 'src/keyboard/layouts/gaze_keyboard_platform_type.enum.dart' show GazeKeyboardPlatformType;
export 'src/keyboard/layouts/gaze_keyboard_type.enum.dart' show GazeKeyboardType;
export 'src/keyboard/sizes/gaze_keyboard_computed_sizes.provider.dart'
    show
        gazeKeyboardComputedFontSizeProvider,
        gazeKeyboardComputedIconSizeProvider,
        gazeKeyboardComputedUtilityFontSizeProvider,
        gazeKeyboardComputedUtilityIconSizeProvider;
export 'src/keyboard/sizes/gaze_keyboard_key_sizing.dart' show GazeKeyboardKeySizing;
export 'src/keyboard/sizes/gaze_keyboard_size_constants.dart'
    show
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
    show gazeKeyboardSpeechToTextAvailableProvider, gazeKeyboardSpeechToTextLocaleProvider, gazeKeyboardSpeechToTextLocalesProvider;
export 'src/keyboard/speech/keyboard_speech_session.provider.dart' show gazeKeyboardSpeechToTextProvider;
export 'src/keyboard/text/gaze_keyboard_scroll_calculator.dart' show GazeKeyboardScrollCalculator;
export 'src/keyboard/text/gaze_keyboard_text_widget.dart' show GazeKeyboardTextWidget;
export 'src/keyboard/text/gaze_text_cursor.extension.dart' show GazeTextCursor;
export 'src/keyboard/text/gaze_text_edits.extension.dart' show GazeTextEdits;
export 'src/keyboard/utility_buttons/gaze_keyboard_copy_button.dart' show GazeKeyboardCopyButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_cut_button.dart' show GazeKeyboardCutButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_delete_all_button.dart' show GazeKeyboardDeleteAllButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_delete_button.dart' show GazeKeyboardDeleteButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_delete_word_button.dart' show GazeKeyboardDeleteWordButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_microphone_button.dart' show GazeKeyboardMicrophoneButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_move_cursor_down_button.dart' show GazeKeyboardMoveCursorDownButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_move_cursor_left_button.dart' show GazeKeyboardMoveCursorLeftButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_move_cursor_right_button.dart' show GazeKeyboardMoveCursorRightButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_move_cursor_up_button.dart' show GazeKeyboardMoveCursorUpButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_paste_button.dart' show GazeKeyboardPasteButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_redo_button.dart' show GazeKeyboardRedoButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_select_button.dart' show GazeKeyboardSelectButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_undo_button.dart' show GazeKeyboardUndoButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_utility_base_button.dart' show GazeKeyboardUtilityBaseButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_utility_button.dart' show GazeKeyboardUtilityButton;
export 'src/keyboard/utility_buttons/gaze_keyboard_utility_buttons.dart' show GazeKeyboardUtilityButtons;
export 'src/l10n/gaze_strings.dart' show GazeStrings;
export 'src/l10n/gaze_strings_scope.dart' show GazeStringsScope;
export 'src/services/click_sound.provider.dart' show gazeButtonMaybePlaySoundProvider;
export 'src/services/gaze_sound_player.dart' show GazeSoundPlayer;
export 'src/services/gaze_speech_input.dart' show GazeSpeechInput;
export 'src/services/gaze_speech_locale.dart' show GazeSpeechLocale, GazeSpeechLocaleListExtension;
export 'src/settings/gaze_in_memory_settings_store.dart' show GazeInMemorySettingsStore;
export 'src/settings/gaze_settings.dart' show GazeSettings;
export 'src/settings/gaze_settings_notifier.dart' show GazeSettingsNotifier;
export 'src/settings/gaze_settings_store.dart' show GazeSettingsStore;
export 'src/settings/gaze_shared_preferences_settings_store.dart' show GazeSharedPreferencesSettingsStore;
export 'src/snap/gaze_snap_engine.dart' show GazeSnapConfig, GazeSnapEngine, GazeSnapUpdate;
export 'src/snap/gaze_snap_rearm.dart' show GazeSnapFire;
export 'src/snap/gaze_snap_resolver.dart' show GazeSnapCandidate, GazeSnapResolver, GazeRectSnapResolver;
export 'src/snap/gaze_snap_target.dart' show GazeSnapTarget;
export 'src/snap/gaze_snap_view_state.dart' show GazeSnapViewState;
export 'src/theme/gaze_theme.dart' show GazeTheme;
export 'src/widgets/button/gaze_button.dart' show GazeButton, GazeButtonProperties, GazeButtonTapTypes;
export 'src/widgets/date_picker/gaze_date_picker.dart' show GazeDatePicker;
export 'src/widgets/gaze_radio_button.dart' show GazeRadioButton;
export 'src/widgets/gaze_text_field.dart' show GazeTextField, GazeTextFieldProperties;
export 'src/widgets/gaze_view.dart' show GazeView;
export 'src/widgets/pointer/gaze_pointer_state.model.dart' show GazePointerState;
export 'src/widgets/pointer/gaze_pointer_type.enum.dart' show GazePointerType;
export 'src/widgets/pointer/view/gaze_pointer_view.dart' show GazePointerView;
export 'src/widgets/pointer/view/pointer_visibility.provider.dart' show gazePointerAlwaysVisibleProvider, gazePointerHistoryNumberProvider;
export 'src/widgets/scrollable/gaze_scrollable.dart' show GazeScrollable, GazeScrollableIndicatorSize;
export 'src/widgets/slider/gaze_slider.dart' show GazeSlider, GazeSliderStepBuilder;
export 'src/widgets/slider/gaze_slider_sizes.dart' show GazeSliderSizes;
export 'src/widgets/slider/gaze_slider_step.dart' show GazeSliderStep;
export 'src/widgets/snap/gaze_pointer_ring.dart' show GazePointerRing;
export 'src/widgets/snap/gaze_snap_highlight.dart' show GazeSnapHighlight;
export 'src/widgets/snap/gaze_snap_highlight_box.dart' show GazeSnapHighlightBox, GazeSnapMorph, gazeSnapMorphDuration, gazeSnapMorphEased;
export 'src/widgets/switch_button/gaze_switch_button.dart' show GazeSwitchButton, GazeSwitchButtonProperties;
export 'src/widgets/target/gaze_target.dart' show GazeTarget, GazeTargetProperties;
export 'src/widgets/toggle_buttons/gaze_toggle_buttons.dart' show GazeToggleButtons, GazeToggleButton;
