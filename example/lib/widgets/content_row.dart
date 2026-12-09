//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../theme/example_theme.dart';

/// A title with a small subtitle on the left and a [child] (the control) on the right.
class ContentRow extends StatelessWidget {
  const ContentRow({super.key, required this.title, this.subtitle = '', required this.child});

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: ExampleTheme.surface, borderRadius: ExampleTheme.borderRadius),
      child: Padding(
        padding: const EdgeInsets.all(ExampleTheme.spaceM),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  if (subtitle.isNotEmpty) Text(subtitle, style: Theme.of(context).textTheme.labelSmall),
                ],
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
