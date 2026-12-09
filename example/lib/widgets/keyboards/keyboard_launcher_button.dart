//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../../navigation/example_page.dart';
import '../../theme/example_theme.dart';

/// Opens the real gaze keyboard of the given [type] so it can be tried out live. Owns its own text controllers (and disposes them).
/// While the keyboard is open the gaze moves to the keyboard route; closing it returns to [route].
class KeyboardLauncherButton extends ConsumerStatefulWidget {
  const KeyboardLauncherButton({
    super.key,
    required this.route,
    required this.type,
    required this.label,
    required this.placeholder,
    this.icon = Icons.keyboard,
  });

  final String route;
  final GazeKeyboardType type;
  final String label;
  final String placeholder;
  final IconData icon;

  @override
  ConsumerState<KeyboardLauncherButton> createState() => _KeyboardLauncherButtonState();
}

class _KeyboardLauncherButtonState extends ConsumerState<KeyboardLauncherButton> {
  final TextEditingController _controller = TextEditingController();
  final UndoHistoryController _undoHistoryController = UndoHistoryController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _undoHistoryController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _showKeyboard() {
    if (GazeKeyboard.isShown) return;
    final gaze = ref.read(gazeInteractiveProvider);
    GazeKeyboard.show(
      context,
      GazeKeyboardState(
        node: _focusNode,
        route: ExampleRoutes.keyboard,
        placeholder: widget.placeholder,
        language: GazeKeyboardLanguage.english,
        type: widget.type,
        controller: _controller,
        undoHistoryController: _undoHistoryController,
        selectedKeyboardPlatformType: GazeKeyboardPlatformType.mobile,
      ),
      () => gaze.currentRoute = ExampleRoutes.keyboard,
      (ctx) => Navigator.of(ctx).pop(),
      (ctx) => gaze.currentRoute = widget.route,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: GazeButton(
        color: ExampleTheme.accent,
        onTap: _showKeyboard,
        properties: GazeButtonProperties(
          route: widget.route,
          direction: Axis.horizontal,
          borderRadius: ExampleTheme.borderRadius,
          innerPadding: const EdgeInsets.symmetric(horizontal: 16),
          icon: Icon(widget.icon, color: ExampleTheme.onAccent),
          text: Text(widget.label, style: ExampleTheme.buttonLabel(selected: true)),
        ),
      ),
    );
  }
}
