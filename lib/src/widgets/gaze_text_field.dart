//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/gaze_simple_notifiers.dart';
import '../theme/gaze_theme.dart';
import 'button/gaze_button.dart';
import 'target/gaze_target.dart';

/// Whether the text of obscured fields is hidden right now; toggled by the visibility button and shared by all [GazeTextField]s.
final obscureTextProvider = NotifierProvider<GazeBoolNotifier, bool>(() => GazeBoolNotifier(true));

/// Configuration of a [GazeTextField]; most values are passed on to the underlying [TextField].
class GazeTextFieldProperties {
  /// Creates the properties.
  GazeTextFieldProperties({
    this.maxLength,
    this.style,
    this.onSaved,
    this.validator,
    this.inputDecoration,
    this.textInputAction,
    this.onFieldSubmitted,
    this.textAlignVertical,
    this.textAlign = TextAlign.start,
    this.cursorRadius = const Radius.circular(2),
    this.enabled = true,
    this.autocorrect = true,
    this.autofocus = false,
    this.enableSuggestions = true,
    this.expands = false,
    this.obscureText = false,
    this.inputFormatters = const [],
    this.dwellMs,
  });

  /// Maximum number of characters; `null` = no limit.
  final int? maxLength;

  /// Text style of the input text.
  final TextStyle? style;

  /// Called when the enclosing form is saved.
  final void Function(String?)? onSaved;

  /// Form validator; returns an error message (shown below the field) or `null` when valid.
  final String? Function(String?)? validator;

  /// Decoration of the text field; its error style is also used for the validation error.
  final InputDecoration? inputDecoration;

  /// The action of the keyboard's action button, e.g. done or next.
  final TextInputAction? textInputAction;

  /// Called with the text when the field is submitted.
  final void Function(String)? onFieldSubmitted;

  /// Vertical alignment of the text within the field.
  final TextAlignVertical? textAlignVertical;

  /// Horizontal alignment of the text within the field.
  final TextAlign textAlign;

  /// Corner radius of the cursor.
  final Radius cursorRadius;

  /// Whether the field accepts input and can be activated by gaze.
  final bool enabled;

  /// Whether the system may autocorrect the text.
  final bool autocorrect;

  /// Whether the field requests focus when it is first built.
  final bool autofocus;

  /// Whether the system may offer input suggestions.
  final bool enableSuggestions;

  /// Whether the field expands to fill the height of its parent.
  final bool expands;

  /// Whether the text is hidden (password field); a button next to the field toggles it.
  final bool obscureText;

  /// Formatters that restrict or transform the input.
  final List<TextInputFormatter> inputFormatters;

  /// Dwell time override in ms (text field and obscure button); `null` = the default dwell time applies.
  final int? dwellMs;
}

/// A text field that is focused by gaze. It opens no system keyboard (the text is fed through [controller]) and can show a visibility button.
class GazeTextField extends ConsumerWidget {
  /// Creates a text field on [route] that edits [controller].
  GazeTextField({Key? key, required this.controller, required this.focusNode, required this.properties, required this.route, this.onChanged, this.onFocus})
    : super(key: key) {
    controller.addListener(() {
      if (onChanged != null) onChanged!(controller.text);
    });
  }

  /// The text being edited.
  final TextEditingController controller;

  /// The focus of the text field.
  final FocusNode focusNode;

  /// The route the field and its visibility button belong to.
  final String route;

  /// Configuration of the field.
  final GazeTextFieldProperties properties;

  /// Called with the new text whenever [controller] changes.
  final void Function(String)? onChanged;

  /// Called when the field is activated by tap or gaze.
  final void Function()? onFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final obscureText = ref.watch(obscureTextProvider);
    return FormField(
      validator: properties.validator,
      onSaved: properties.onSaved,
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GazeTextField(
              textField: _TextFieldGazeTarget(
                route: route,
                onTap: onFocus?.call,
                properties: properties,
                controller: controller,
                focusNode: focusNode,
                obscureText: obscureText,
              ),
              obscureText: properties.obscureText,
              obscureButton: _TextFieldObscureTextGazeButton(
                route: route,
                dwellMs: properties.dwellMs,
                enabled: properties.enabled,
                icon: ref.watch(obscureTextProvider) ? Icons.visibility_off : Icons.visibility,
                onTap: () => ref.read(obscureTextProvider.notifier).toggle(),
              ),
            ),
            if (state.hasError) _TextFieldValidationError(text: state.errorText ?? ' - ', style: properties.inputDecoration?.errorStyle),
          ],
        );
      },
    );
  }
}

class _GazeTextField extends StatelessWidget {
  const _GazeTextField({required this.textField, required this.obscureText, required this.obscureButton});

  final _TextFieldGazeTarget textField;
  final bool obscureText;
  final _TextFieldObscureTextGazeButton obscureButton;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        textField,
        if (obscureText) ...[const SizedBox(width: 10), obscureButton],
      ],
    );
  }
}

class _TextFieldGazeTarget extends StatefulWidget {
  const _TextFieldGazeTarget({
    required this.route,
    required this.properties,
    required this.controller,
    required this.focusNode,
    required this.obscureText,
    required this.onTap,
  });

  final String route;
  final GazeTextFieldProperties properties;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool obscureText;
  final void Function()? onTap;

  @override
  State<_TextFieldGazeTarget> createState() => _TextFieldGazeTargetState();
}

class _TextFieldGazeTargetState extends State<_TextFieldGazeTarget> {
  // Stable across rebuilds: the key is the identity of the registered snap target.
  final GlobalKey _key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final properties = widget.properties;
    return Flexible(
      child: GazeTarget(
        onGazed: widget.onTap,
        wrappedKey: _key,
        properties: GazeTargetProperties(route: widget.route, gazeInteractive: properties.enabled, durationMs: properties.dwellMs),
        wrappedWidget: Positioned.directional(
          textDirection: TextDirection.ltr,
          // Its own semantics node: without it the field merges into the nearest enclosing node (e.g. a whole list item), and platform pointers that
          // snap to accessibility elements (iOS AssistiveTouch Snap to Item) select that whole area instead of the field.
          child: Semantics(
            container: true,
            child: TextField(
              focusNode: widget.focusNode,
              controller: widget.controller,
              keyboardType: TextInputType.none,
              onTap: widget.onTap,
              // GazeTextFieldProperties
              maxLength: properties.maxLength,
              style: properties.style,
              decoration: properties.inputDecoration,
              textInputAction: properties.textInputAction,
              onSubmitted: properties.onFieldSubmitted,
              textAlignVertical: properties.textAlignVertical,
              textAlign: properties.textAlign,
              cursorRadius: properties.cursorRadius,
              enabled: properties.enabled,
              autocorrect: properties.autocorrect,
              autofocus: properties.autofocus,
              enableSuggestions: properties.enableSuggestions,
              expands: properties.expands,
              obscureText: properties.obscureText && widget.obscureText,
              maxLines: properties.obscureText ? 1 : null,
              inputFormatters: properties.inputFormatters,
            ),
          ),
        ),
      ),
    );
  }
}

class _TextFieldObscureTextGazeButton extends StatelessWidget {
  const _TextFieldObscureTextGazeButton({required this.route, required this.icon, required this.enabled, required this.onTap, this.dwellMs});

  final String route;
  final int? dwellMs;
  final IconData icon;
  final bool enabled;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = GazeTheme.of(context);
    final background = enabled ? theme.accent : theme.disabledButton;
    return SizedBox(
      width: 70,
      child: GazeButton(
        color: background,
        disabledColor: background,
        onTap: onTap,
        properties: GazeButtonProperties(
          route: route,
          animationDuration: dwellMs,
          innerPadding: const EdgeInsets.symmetric(vertical: 24),
          gazeInteractive: enabled,
          icon: Icon(icon, color: enabled ? theme.contentOn(background) : theme.disabledContent),
        ),
      ),
    );
  }
}

class _TextFieldValidationError extends StatelessWidget {
  const _TextFieldValidationError({required this.style, required this.text});

  final TextStyle? style;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 5),
      child: Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
