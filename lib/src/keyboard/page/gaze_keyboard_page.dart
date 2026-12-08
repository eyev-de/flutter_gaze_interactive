//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../theme/gaze_theme.dart';
import '../../widgets/pointer/view/gaze_pointer_view.dart';
import '../gaze_keyboard_state.dart';
import '../gaze_keyboard_widget.dart';
import '../layouts/gaze_keyboard_layouts.dart';
import '../layouts/gaze_keyboard_type.enum.dart';
import '../text/gaze_keyboard_text_widget.dart';
import '../utility_buttons/gaze_keyboard_utility_buttons.dart';
import 'gaze_keyboard_delete_buttons.dart';
import 'gaze_keyboard_submit_button.dart';
import 'keyboard_mail_completions.dart';

/// The full-screen content of the keyboard dialog: header, text row, utility row, optional mail completions and the keys grid.
class GazeKeyboardPage extends StatefulWidget {
  /// Creates the keyboard page for [state]; [onBack] is called by the submit button.
  const GazeKeyboardPage({super.key, required this.state, this.onBack});

  /// The keyboard state shown and edited by the page.
  final GazeKeyboardState state;

  /// Called with the page context when the submit button is pressed; the host pops the dialog there.
  final void Function(BuildContext)? onBack;

  @override
  State<GazeKeyboardPage> createState() => _GazeKeyboardPageState();
}

class _GazeKeyboardPageState extends State<GazeKeyboardPage> {
  final _scrollController = ScrollController();
  final _node = FocusNode();

  @override
  void dispose() {
    _scrollController.dispose();
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final onBack = widget.onBack;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Scale everything with the display: the text field and utility rows are exactly one key row high.
        // The screen is divided into key-row units: the keys grid takes keyRows of them, the text field and
        // utility rows one each (plus the mail completions row for email), and the top spacer keeps two.
        final keyRows = GazeKeyboardLayouts.rowCount(state);
        final contentRows = 2 + (state.type == GazeKeyboardType.email ? 1 : 0);
        final double height = (constraints.maxHeight - 20) / (keyRows + contentRows + 2);
        // One key of the keys grid below: every utility button is exactly one key wide and the rows span the
        // full screen width, aligning with the keys grid.
        final keyColumns = GazeKeyboardLayouts.keyColumns(state);
        final double keyWidth = constraints.maxWidth / keyColumns;
        // Paint the background across the whole screen (including the bottom
        // safe-area inset, e.g. the home indicator) so no transparent gap shows
        // the screen behind. The SafeArea only keeps the interactive content
        // (keys) clear of the bottom inset.
        return DecoratedBox(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: GazeTheme.of(context).surface),
          child: SafeArea(
            top: false,
            left: false,
            right: false,
            child: Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // The area above the text row is otherwise empty; the app can put a header there (state.headerView,
                    // e.g. the message being answered). Bottom-aligned so it sits directly over the text field, inside
                    // the room the spacer had - the keyboard's own rows never move because of it.
                    Expanded(
                      child: state.headerView == null ? const SizedBox.shrink() : Align(alignment: Alignment.bottomCenter, child: state.headerView),
                    ),
                    // Text Widget row: submit (two keys) | text field | delete char | delete word -
                    // full screen width, aligning with the keys grid below.
                    SizedBox(
                      height: height,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Submit Button - two keys wide on the left, like the speak button on the talk page
                          SizedBox(
                            width: 2 * keyWidth,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
                              child: GazeKeyboardSubmitButton(state: state, height: height, onBack: onBack),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
                              // Subtract vertical padding from text field size
                              child: GazeKeyboardTextWidget(state: state, node: _node, minHeight: height - 6, scrollController: _scrollController),
                            ),
                          ),
                          // Delete char and delete word - right of the text field (one two-key wide delete button while selecting)
                          GazeKeyboardDeleteButtons(state: state, node: _node, keyWidth: keyWidth, height: height),
                        ],
                      ),
                    ),
                    // Utility Buttons - below the text field, every button one key in size, undo/redo below the submit
                    // button and delete all below the delete word button
                    SizedBox(
                      height: height,
                      child: GazeKeyboardUtilityButtons(state: state, node: _node, type: state.type, keyWidth: keyWidth),
                    ),
                    // Validation widget for the entered text - centered directly below the text field
                    if (state.validationView != null) Center(child: state.validationView),
                    // Mail proposals
                    if (state.type == GazeKeyboardType.email)
                      SizedBox(
                        height: height,
                        child: KeyboardMailCompletions(state: state, node: _node),
                      ),
                    // Keys grid - exactly keyRows key rows high, so every row above matches one key row. The app can
                    // swap the grid for a view of its own (state.keysOverride, e.g. an emoji keyboard) in the same box.
                    SizedBox(
                      height: keyRows * height + 20,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: ValueListenableBuilder<Widget?>(
                          valueListenable: state.keysOverride,
                          builder: (context, override, keys) => override ?? keys!,
                          child: GazeKeyboardWidget(state: state),
                        ),
                      ),
                    ),
                  ],
                ),
                GazePointerView(),
              ],
            ),
          ),
        );
      },
    );
  }
}
