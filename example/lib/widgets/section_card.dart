//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../theme/example_theme.dart';

/// A surface card (radius 16) with a [title], a one-line [description] in caption style and either a [child] below them or a
/// [trailing] control on the right (a switch, say).
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, this.description, this.child, this.trailing})
    : assert(child == null || trailing == null, 'use either child or trailing');

  final String title;
  final String? description;

  /// Control below the texts.
  final Widget? child;

  /// Control right of the texts, vertically centered.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text(title, style: ExampleTheme.itemTitle),
        if (description != null) Text(description!, style: ExampleTheme.caption),
      ],
    );
    return DecoratedBox(
      decoration: const BoxDecoration(color: ExampleTheme.surface, borderRadius: ExampleTheme.borderRadius),
      child: Padding(
        padding: const EdgeInsets.all(ExampleTheme.spaceM),
        child: trailing != null
            ? Row(
                spacing: ExampleTheme.spaceM,
                children: [
                  Expanded(child: texts),
                  trailing!,
                ],
              )
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: ExampleTheme.spaceM, children: [texts, ?child]),
      ),
    );
  }
}
