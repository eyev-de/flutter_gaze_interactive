//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:gaze_interactive/api.dart';

import '../navigation/example_page.dart';
import '../widgets/gaze_page.dart';
import '../widgets/keyboards/keyboard_launcher_button.dart';
import '../widgets/keyboards/keyboard_size_controls.dart';
import '../widgets/keyboards/search_text_field.dart';

/// Keyboards: a text field that opens the keyboard, one launcher per keyboard variant and the keyboard sizing.
class KeyboardsPage extends StatelessWidget {
  const KeyboardsPage({super.key});

  static final String _route = ExamplePage.keyboards.route;

  @override
  Widget build(BuildContext context) {
    return GazePage(
      route: _route,
      title: 'Keyboards',
      children: [
        SearchTextField(route: _route),
        Text('Keyboard variants', style: Theme.of(context).textTheme.titleLarge),
        KeyboardLauncherButton(
          route: _route,
          type: KeyboardType.extended,
          label: 'Show keyboard (extended)',
          placeholder: 'Type to preview the keyboard sizing',
        ),
        KeyboardLauncherButton(
          route: _route,
          type: KeyboardType.editor,
          label: 'Show keyboard (editor)',
          placeholder: 'Editor keyboard',
          icon: Icons.edit_note,
        ),
        KeyboardLauncherButton(
          route: _route,
          type: KeyboardType.speak,
          label: 'Show keyboard (speak)',
          placeholder: 'Speak keyboard',
          icon: Icons.record_voice_over,
        ),
        KeyboardLauncherButton(route: _route, type: KeyboardType.email, label: 'Show keyboard (email)', placeholder: 'Email keyboard', icon: Icons.email),
        KeyboardSizeControls(route: _route),
      ],
    );
  }
}
