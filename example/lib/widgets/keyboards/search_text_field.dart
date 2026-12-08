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

/// A [GazeTextField] that opens the extended gaze keyboard on focus. Owns its own text controllers (and disposes them).
class SearchTextField extends ConsumerStatefulWidget {
  const SearchTextField({super.key, required this.route});

  final String route;

  @override
  ConsumerState<SearchTextField> createState() => _SearchTextFieldState();
}

class _SearchTextFieldState extends ConsumerState<SearchTextField> {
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

  @override
  Widget build(BuildContext context) {
    final gaze = ref.read(gazeInteractiveProvider);
    return GazeTextField(
      route: widget.route,
      focusNode: _focusNode,
      controller: _controller,
      onChanged: (value) {},
      properties: GazeTextFieldProperties(
        obscureText: true,
        style: ExampleTheme.body.copyWith(fontSize: 20),
        // A filled field with a visible outline, so it stands out from the card (the default underline-free field vanished in it).
        inputDecoration: InputDecoration(
          hintText: 'Search',
          hintStyle: ExampleTheme.body.copyWith(fontSize: 20, color: ExampleTheme.textMuted),
          prefixIcon: const Icon(Icons.search_sharp, color: ExampleTheme.accent),
          filled: true,
          fillColor: ExampleTheme.background,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          enabledBorder: OutlineInputBorder(
            borderRadius: ExampleTheme.borderRadius,
            borderSide: const BorderSide(color: ExampleTheme.accent, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: ExampleTheme.borderRadius,
            borderSide: const BorderSide(color: ExampleTheme.accent, width: 3),
          ),
        ),
      ),
      onFocus: () {
        GazeKeyboard.show(
          context,
          GazeKeyboardState(
            node: _focusNode,
            route: ExampleRoutes.keyboard,
            placeholder: 'Search',
            language: GazeKeyboardLanguage.english,
            type: GazeKeyboardType.extended,
            controller: _controller,
            undoHistoryController: _undoHistoryController,
            selectedKeyboardPlatformType: GazeKeyboardPlatformType.mobile,
          ),
          () => gaze.currentRoute = ExampleRoutes.keyboard,
          (ctx) => Navigator.of(ctx).pop(),
          (ctx) => gaze.currentRoute = widget.route,
        );
      },
    );
  }
}
