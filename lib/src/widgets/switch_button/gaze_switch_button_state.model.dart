//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//
import 'package:freezed_annotation/freezed_annotation.dart';

part 'gaze_switch_button_state.model.freezed.dart';

/// Toggle and gaze interactivity state of a `GazeSwitchButton`.
@freezed
sealed class GazeSwitchButtonState with _$GazeSwitchButtonState {
  factory GazeSwitchButtonState({required bool toggled, @Default(false) bool gazeInteractive}) = _GazeSwitchButtonState;

  GazeSwitchButtonState._();
}
