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
import '../widgets/keyboards/search_text_field.dart';
import '../widgets/section_card.dart';

/// Keyboards: a gaze text field that opens the keyboard and one launcher per keyboard variant, each with a short description.
///
/// The key color and the key sizes are set on the Settings page.
class KeyboardsPage extends StatelessWidget {
  const KeyboardsPage({super.key});

  static final String _route = ExamplePage.keyboards.route;

  @override
  Widget build(BuildContext context) {
    return GazePage(
      route: _route,
      title: 'Keyboards',
      children: [
        Text('Gaze text field', style: Theme.of(context).textTheme.titleLarge),
        SectionCard(
          title: 'Look at the field to type',
          description:
              'A gaze text field is a text field you select with your eyes. Looking at it opens the gaze keyboard; every key you select lands in the field. '
              'Close the keyboard with the submit button at its top left (or the hide key, where the layout has one) to return to the page with the text in the field. '
              'This field hides what you type.',
          child: SearchTextField(route: _route),
        ),
        Text('Keyboard variants', style: Theme.of(context).textTheme.titleLarge),
        Text('Each button opens the real keyboard. Key color and sizes: see Settings.', style: Theme.of(context).textTheme.labelSmall),
        SectionCard(
          title: 'Extended',
          description:
              'The default for general text, such as search or form fields: letters with a shift key and the layers for numbers and symbols, a space bar and a hide key. '
              'Above the keys: delete and delete word, undo and redo, select, cursor left / right, copy, paste, cut and delete all, plus a microphone for dictation.',
          child: KeyboardLauncherButton(route: _route, type: GazeKeyboardType.extended, label: 'Show keyboard (extended)', placeholder: 'Extended keyboard'),
        ),
        SectionCard(
          title: 'Editor',
          description:
              'For longer, multi-line text. Instead of the hide key it adds Enter (new line) and Tab keys, and the utility row gets cursor up and down buttons '
              'so you can move through several lines.',
          child: KeyboardLauncherButton(
            route: _route,
            type: GazeKeyboardType.editor,
            label: 'Show keyboard (editor)',
            placeholder: 'Editor keyboard',
            icon: Icons.edit_note,
          ),
        ),
        SectionCard(
          title: 'Speak',
          description:
              'For dictation with speech to text: a reduced, letters-only layout with a few punctuation keys and a wide space bar, without number or symbol layers, '
              'so the keys stay big while you mostly talk and only correct words by gaze.',
          child: KeyboardLauncherButton(
            route: _route,
            type: GazeKeyboardType.speak,
            label: 'Show keyboard (speak)',
            placeholder: 'Speak keyboard',
            icon: Icons.record_voice_over,
          ),
        ),
        SectionCard(
          title: 'Email',
          description:
              'For e-mail addresses: a row of address completions such as @gmail.com sits above the keys, and a dedicated @ / . key takes the place of the space bar, '
              'which an address does not need.',
          child: KeyboardLauncherButton(
            route: _route,
            type: GazeKeyboardType.email,
            label: 'Show keyboard (email)',
            placeholder: 'Email keyboard',
            icon: Icons.email,
          ),
        ),
      ],
    );
  }
}
