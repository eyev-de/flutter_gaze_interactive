//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../core/gaze_dwell_group.enum.dart';
import '../../gaze_interactive_state.dart';
import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_color_contrast.dart';
import '../../theme/gaze_theme.dart';
import '../../widgets/button/gaze_button.dart';
import '../../widgets/pointer/view/gaze_pointer_view.dart';

/// Asks before the whole text of [controller] is cleared. The gaze route moves onto the dialog (a sub route of [route]) while it is open, so only its
/// buttons are gaze interactive. The texts [title], [text], [cancelText] and [confirmText] default to the `GazeStrings` of the context.
Future<void> showGazeKeyboardDeleteAllDialog(
  BuildContext context, {
  required GazeInteractiveState gazeInteractive,
  required TextEditingController controller,
  required String route,
  String? title,
  String? text,
  String? cancelText,
  String? confirmText,
}) {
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
            title ?? strings.delete,
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.onSurface, fontSize: 30, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: MediaQuery.of(dialogContext).size.width / 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text ?? strings.deleteAllDialogText,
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
                          text: cancelText ?? strings.cancel,
                          route: dialogRoute,
                          color: theme.destructive,
                          textColor: theme.destructive.onColor(theme: theme),
                          onTap: () => Navigator.of(dialogContext).pop(),
                        ),
                      ),
                    ),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: _DeleteAllDialogButton(
                          text: confirmText ?? strings.delete,
                          route: dialogRoute,
                          color: theme.accent,
                          textColor: theme.accent.onColor(theme: theme),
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
