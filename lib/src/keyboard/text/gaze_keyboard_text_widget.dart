//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions.dart';
import '../../gaze_interactive_provider.dart';
import '../../theme/gaze_color_contrast.dart';
import '../../theme/gaze_theme.dart';
import '../../widgets/button/gaze_button.dart';
import '../../widgets/scrollable/gaze_scrollable.dart';
import '../gaze_keyboard_state.dart';
import '../hardware_keys/gaze_keyboard_hardware_keys.dart';
import '../layouts/gaze_keyboard_type.enum.dart';
import '../utility_buttons/gaze_keyboard_microphone_button.dart';
import 'gaze_keyboard_scroll_calculator.dart';

/// The text field of the keyboard: a read-only field that shows [GazeKeyboardState.controller], scrolls to the cursor and carries the microphone button.
class GazeKeyboardTextWidget extends StatefulWidget {
  /// Creates the text field; it is at least [minHeight] high and grows up to [maxLines] lines.
  GazeKeyboardTextWidget({
    Key? key,
    required this.node,
    required this.state,
    required this.scrollController,
    this.onTap,
    this.maxLines = 10,
    this.minHeight = 100,
    this.textStyle = const TextStyle(
      fontFamily: 'Roboto',
      fontSize: 24,
      wordSpacing: 0,
      letterSpacing: 0,
      fontStyle: FontStyle.normal,
      fontWeight: FontWeight.normal,
    ),
  }) : super(key: key);

  /// Focus node of the text field.
  final FocusNode node;

  /// The keyboard state whose controller, formatters and route the field uses.
  final GazeKeyboardState state;

  /// Called when the field is tapped; without it the field is not a gaze target.
  final void Function()? onTap;

  /// Maximum number of visible lines before the field scrolls.
  final int maxLines;

  /// Minimum height of the field.
  final double minHeight;

  /// Style of the text; without a color it uses [GazeTheme.onSurface].
  final TextStyle textStyle;

  /// Scroll controller of the field's text; kept in sync with the cursor.
  final ScrollController scrollController;

  @override
  State<GazeKeyboardTextWidget> createState() => _GazeKeyboardTextWidgetState();
}

class _GazeKeyboardTextWidgetState extends State<GazeKeyboardTextWidget> {
  final cupertinoTextFieldKey = GlobalKey();

  late GazeKeyboardScrollCalculator scrollCalculator;

  @override
  void initState() {
    super.initState();
    widget.state.controller.addListener(_autoScroll);
    scrollCalculator = GazeKeyboardScrollCalculator(
      controller: widget.state.controller,
      scrollController: widget.scrollController,
      textFieldGlobalKey: cupertinoTextFieldKey,
      textFieldPadding: const EdgeInsets.all(20),
      textStyle: widget.textStyle,
    );
  }

  @override
  void deactivate() {
    widget.state.controller.removeListener(_autoScroll);
    super.deactivate();
  }

  void _autoScroll() {
    // delay necessary since the listener is called multiple times
    Future.delayed(const Duration(milliseconds: 200), () {
      // The keyboard can be gone by now - closed within the delay window (submit or dismiss right after a keystroke).
      // The scroll view is disposed then, and reading the controller would throw the "not attached to any scroll views"
      // assertion as an uncaught async error.
      if (!mounted || !widget.scrollController.hasClients) return;
      final textOffset = widget.state.controller.selection.baseOffset;
      if (textOffset <= 0) return;
      final offset = scrollCalculator.calcScrollOffset();
      if (offset != null && widget.scrollController.hasClients) {
        widget.scrollController.animateTo(offset, duration: const Duration(milliseconds: 200), curve: Curves.fastOutSlowIn);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = GazeTheme.of(context);
    // The field is a faded accent on the surface: its text and cursor take the contrast color of what the user sees.
    final fieldContent = theme.accent.disabled.onColor(theme: theme);
    return GazeScrollable(
      indicatorSize: GazeScrollableIndicatorSize.small,
      route: widget.state.route,
      controller: widget.scrollController,
      child: GazeButton(
        onTap: widget.onTap,
        // Keyboard text field should be snapped to
        properties: GazeButtonProperties(route: widget.state.route, gazeInteractive: widget.onTap != null),
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            // The read-only field leaves the semantics while the host switched keyboardFieldSemantics off (the microphone stays in).
            ValueListenableBuilder<bool>(
              valueListenable: ProviderScope.containerOf(context, listen: false).read(gazeInteractiveProvider).keyboardFieldSemanticsListenable,
              builder: (context, enabled, child) => ExcludeSemantics(excluding: !enabled, child: child),
              child: Container(
                constraints: BoxConstraints(minHeight: widget.minHeight),
                // readOnly below also blocks every hardware key; on desktop (and on mobile in debug builds) this wrapper feeds them
                // into state.controller through the gaze keys' edit path while the field (or anything inside it) has the focus.
                child: GazeKeyboardHardwareKeys(
                  state: widget.state,
                  child: CupertinoTextField(
                    key: cupertinoTextFieldKey,
                    // This is a fully custom on-screen / gaze keyboard: all edits go
                    // through `state.controller`, which is the single source of truth.
                    // readOnly stops the field from opening a platform text-input
                    // connection that asynchronously echoes editing values back and
                    // could clobber the controller's value/selection mid-typing.
                    readOnly: true,
                    showCursor: true,
                    autofocus: true,
                    minLines: 1,
                    undoController: widget.state.undoHistoryController,
                    maxLines: widget.maxLines,
                    style: scrollCalculator.textStyle.copyWith(color: scrollCalculator.textStyle.color ?? fieldContent),
                    padding: scrollCalculator.textFieldPadding,
                    focusNode: widget.node,
                    scrollController: widget.scrollController,
                    controller: widget.state.controller,
                    placeholder: widget.state.placeholder,
                    cursorColor: fieldContent,
                    keyboardType: TextInputType.none,
                    suffix: widget.state.type != GazeKeyboardType.email ? SizedBox(height: widget.minHeight, width: 70) : null,
                    decoration: BoxDecoration(color: theme.accent.disabled, borderRadius: const BorderRadius.all(Radius.circular(20))),
                    inputFormatters: widget.state.inputFormatters,
                  ),
                ),
              ),
            ),
            if (widget.state.type != GazeKeyboardType.email)
              Positioned.fill(
                child: _GazeKeyboardTextSuffix(state: widget.state, node: widget.node, height: widget.minHeight),
              ),
          ],
        ),
      ),
    );
  }
}

class _GazeKeyboardTextSuffix extends StatelessWidget {
  const _GazeKeyboardTextSuffix({required this.state, required this.node, this.height});

  final GazeKeyboardState state;
  final FocusNode node;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomRight,
      child: GazeKeyboardMicrophoneButton(
        state: state,
        node: node,
        height: height,
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
      ),
    );
  }
}
