//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:gaze_interactive/api.dart';

import '../navigation/example_page.dart';
import '../theme/example_theme.dart';
import '../widgets/content_row.dart';
import '../widgets/date_button.dart';
import '../widgets/debug_example_button.dart';
import '../widgets/gaze_page.dart';

/// Buttons: the random-shape button, date picker, switch button and radio buttons.
class ButtonsPage extends StatefulWidget {
  const ButtonsPage({super.key});

  @override
  State<ButtonsPage> createState() => _ButtonsPageState();
}

class _ButtonsPageState extends State<ButtonsPage> {
  static final String _route = ExamplePage.buttons.route;

  DateTime _dateTime = DateTime.now();
  int _radio = 0;

  @override
  Widget build(BuildContext context) {
    return GazePage(
      route: _route,
      title: 'Buttons',
      children: [
        Center(child: DebugExampleButton(route: _route)),
        ContentRow(
          subtitle: 'Date',
          title: _dateTime.toString(),
          child: DateButton(route: _route, selected: ({required DateTime value}) => setState(() => _dateTime = value)),
        ),
        ContentRow(
          title: 'Example Switch Button',
          subtitle: 'Clickable without value change',
          child: GazeSwitchButton(
            route: _route,
            value: true,
            onChanged: (_) {},
            properties: GazeSwitchButtonProperties(
              gazeInteractive: true,
              labelTextStyle: const TextStyle(fontSize: 10),
              activeColor: ExampleTheme.accent,
              inactiveColor: ExampleTheme.textMuted,
              backgroundColor: ExampleTheme.surface,
            ),
          ),
        ),
        ContentRow(
          title: 'Radio buttons',
          subtitle: 'Selected: ${_radio + 1}',
          child: Row(
            spacing: 24,
            children: [
              for (var i = 0; i < 3; i++)
                GazeRadioButton(
                  route: _route,
                  color: ExampleTheme.accent,
                  selected: _radio == i,
                  innerPadding: const EdgeInsets.all(20),
                  onTap: () => setState(() => _radio = i),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
