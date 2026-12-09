//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gaze_interactive/api.dart';

import '../navigation/example_page.dart';
import '../theme/example_theme.dart';

/// Opens the gaze date picker. The gaze moves to the date picker route while the dialog is open and back to [route] afterwards.
class DateButton extends ConsumerWidget {
  const DateButton({super.key, required this.route, required this.selected});

  final String route;
  final void Function({required DateTime value}) selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gaze = ref.read(gazeInteractiveProvider);
    return SizedBox(
      width: 200,
      height: 80,
      child: GazeButton(
        color: ExampleTheme.accent,
        properties: GazeButtonProperties(
          text: Text('Select', style: ExampleTheme.buttonLabel(selected: true)),
          route: route,
        ),
        onTap: () async {
          gaze.currentRoute = ExampleRoutes.datePicker;
          final now = DateTime.now();
          await showDialog<void>(
            context: context,
            builder: (context) {
              return GazeDatePicker(
                route: ExampleRoutes.datePicker,
                initialDate: now,
                firstDate: DateTime(now.year - 10, now.month, now.day),
                lastDate: DateTime(now.year + 10, now.month, now.day),
                cancelled: (context) => Navigator.of(context).pop(),
                selected: (value, context) {
                  Navigator.of(context).pop();
                  selected(value: value);
                },
              );
            },
          );
          gaze.currentRoute = route;
        },
      ),
    );
  }
}
