//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces the layer rules of `lib/src` by reading the import directives of every Dart file.
void main() {
  final srcDir = Directory('lib/src');
  final importPattern = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''', multiLine: true);

  /// The files under `lib/src` with the path (relative to `lib/src`) and the imported paths, resolved relative to `lib/src`.
  List<({String path, List<String> imports})> sources() {
    final base = srcDir.absolute.uri;
    return [
      for (final file in srcDir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')))
        (
          path: file.absolute.uri.path.substring(base.path.length),
          imports: [
            for (final match in importPattern.allMatches(file.readAsStringSync()))
              if (!match.group(1)!.startsWith('dart:')) _resolve(file, match.group(1)!, base),
          ],
        ),
    ];
  }

  test('nothing under lib/src imports the public api.dart', () {
    final offenders = [
      for (final source in sources())
        for (final import in source.imports)
          if (import.endsWith('api.dart') && import.startsWith('package:gaze_interactive/')) '${source.path} -> $import',
    ];
    expect(offenders, isEmpty);
  });

  test('nothing outside lib/src/keyboard imports the keyboard layer', () {
    expect(sources().where((s) => s.path.startsWith('keyboard/')), isNotEmpty);
    final offenders = [
      for (final source in sources())
        if (!source.path.startsWith('keyboard/'))
          for (final import in source.imports)
            if (import.startsWith('keyboard/')) '${source.path} -> $import',
    ];
    expect(offenders, isEmpty, reason: 'The keyboard is a self-contained layer: it may use the core, but the core never uses it.');
  });

  test('the keyboard layer only depends on core, widgets, services, settings, theme and l10n', () {
    const allowed = {'keyboard', 'core', 'widgets', 'services', 'settings', 'theme', 'l10n'};
    const allowedRootFiles = {'gaze_interactive_provider.dart', 'gaze_interactive_state.dart'};
    final offenders = [
      for (final source in sources())
        if (source.path.startsWith('keyboard/'))
          for (final import in source.imports)
            if (!import.startsWith('package:'))
              if (import.contains('/') ? !allowed.contains(import.split('/').first) : !allowedRootFiles.contains(import)) '${source.path} -> $import',
    ];
    expect(offenders, isEmpty);
  });

  test('the core, settings and registry layers never import the widgets', () {
    final offenders = [
      for (final source in sources())
        if (source.path.startsWith('core/') || source.path.startsWith('settings/') || source.path.startsWith('registry/'))
          for (final import in source.imports)
            if (import.startsWith('widgets/') || import.startsWith('keyboard/')) '${source.path} -> $import',
    ];
    expect(offenders, isEmpty);
  });
}

/// The import [target] of [file] as a path relative to `lib/src` (package imports stay as they are).
String _resolve(File file, String target, Uri base) {
  if (target.startsWith('package:')) return target;
  final resolved = file.absolute.uri.resolve(target);
  return resolved.path.substring(base.path.length);
}
