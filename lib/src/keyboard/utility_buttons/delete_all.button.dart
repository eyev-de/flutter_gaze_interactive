//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dwell_group.dart';
import '../../core/extensions.dart';
import '../../core/gaze_platform.dart';
import '../../gaze_interactive_provider.dart';
import '../../gaze_interactive_state.dart';
import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../../widgets/button/button.dart';
import '../../widgets/pointer/view/pointer_view.dart';
import '../text/text_editing_controller_notifier.dart';
import 'gaze_keyboard_utility_base_button.dart';
import 'gaze_keyboard_utility_button.dart';

/// Clears the whole text of the [controller] after a confirmation dialog.
class DeleteAllButton extends GazeKeyboardUtilityButton {
  /// Creates a delete all button for [controller] in the gaze [route].
  DeleteAllButton({
    super.key,
    required super.node,
    required super.state,
    super.label,
    required this.controller,
    required this.route,
    this.dialogTitle,
    this.dialogText,
    this.dialogCancelText,
    this.dialogConfirmText,
  });

  /// The controller whose text is cleared.
  final TextEditingController controller;

  /// The gaze route the button is active on (the dialog uses a sub route).
  final String route;

  /// Texts of the confirmation dialog; `null` = the [GazeStrings] of the context.
  final String? dialogTitle;

  /// Message of the dialog.
  final String? dialogText;

  /// Text of the cancel button.
  final String? dialogCancelText;

  /// Text of the confirm button.
  final String? dialogConfirmText;

  /// Rebuilds the button when the text of the controller changes.
  late final controllerTextProvider = NotifierProvider<TextEditingControllerTextNotifier, String>(
    () => TextEditingControllerTextNotifier(controller: controller),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = GazeTheme.of(context);
    final text = ref.watch(controllerTextProvider);
    final labelText = label ?? GazeStrings.of(context).deleteAll;
    return GazeKeyboardUtilityBaseButton(
      route: route,
      gazeInteractive: text != '',
      horizontal: labelText.isEmpty,
      backgroundColor: text == '' ? theme.accent.disabled : theme.destructive.background,
      text: labelText.isEmpty ? null : labelText,
      iconColor: text == '' ? theme.disabledContent : theme.onDestructive,
      textStyle: TextStyle(color: text == '' ? theme.disabledContent : theme.onDestructive),
      icon: GazePlatform.isApple ? CupertinoIcons.delete : Icons.delete,
      onTap: text == ''
          ? null
          : () {
              node.requestFocus();
              _showConfirmationDialog(context, ref.read(gazeInteractiveProvider));
            },
    );
  }

  Future<void> _showConfirmationDialog(BuildContext context, GazeInteractiveState gazeInteractive) {
    final dialogRoute = '$route/dialog';
    final theme = GazeTheme.of(context);
    final strings = GazeStrings.of(context);
    // Move the gaze route onto the dialog so only its buttons are gaze-interactive while it is open.
    gazeInteractive.currentRoute = dialogRoute;
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (dialogContext) => Stack(
        children: [
          AlertDialog(
            backgroundColor: theme.surface,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
            title: Text(
              dialogTitle ?? strings.delete,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.onSurface, fontSize: 30, fontWeight: FontWeight.bold),
            ),
            content: SizedBox(
              width: MediaQuery.of(dialogContext).size.width / 2,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    dialogText ?? strings.deleteAllDialogText,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.onSurface, fontSize: 20),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: _DeleteAllDialogButton(
                            text: dialogCancelText ?? strings.cancel,
                            route: dialogRoute,
                            color: theme.destructive,
                            textColor: theme.onDestructive,
                            onTap: () => Navigator.of(dialogContext).pop(),
                          ),
                        ),
                      ),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: _DeleteAllDialogButton(
                            text: dialogConfirmText ?? strings.delete,
                            route: dialogRoute,
                            color: theme.accent,
                            textColor: theme.onAccent,
                            onTap: () {
                              controller.text = '';
                              Navigator.of(dialogContext).pop();
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          GazePointerView(),
        ],
      ),
    ).then((_) => gazeInteractive.currentRoute = route);
  }
}

class _DeleteAllDialogButton extends StatelessWidget {
  const _DeleteAllDialogButton({required this.text, required this.route, required this.color, required this.textColor, required this.onTap});

  final String text;
  final String route;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GazeButton(
      color: color,
      onTap: onTap,
      properties: GazeButtonProperties(
        route: route,
        dwellGroup: GazeDwellGroup.keyboard,
        withSound: true,
        direction: Axis.horizontal,
        innerPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
        text: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
