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

  test('every folder under lib/src has a layer rule', () {
    final folders = {
      for (final source in sources())
        if (source.path.contains('/')) source.path.split('/').first,
    };
    expect(folders.difference({..._layerDependencies.keys, 'keyboard'}), isEmpty, reason: 'Add the new folder to _layerDependencies.');
  });

  group('lib/api.dart', () {
    final api = File('lib/api.dart').readAsStringSync();
    final exports = RegExp(r'''^export\s+['"]([^'"]+)['"]([^;]*);''', multiLine: true).allMatches(api).toList();

    /// The symbols named in the `show` clauses.
    Set<String> exportedSymbols() => {
      for (final match in exports)
        for (final name in match.group(2)!.replaceFirst(RegExp(r'^\s*show\s+'), '').split(','))
          if (name.trim().isNotEmpty) name.trim(),
    };

    test('only exports files of lib/src with an explicit show list', () {
      expect(exports, isNotEmpty);
      final offenders = [
        for (final match in exports)
          if (!match.group(1)!.startsWith('src/') || !RegExp(r'^\s*show\s+\w').hasMatch(match.group(2)!)) match.group(0)!,
      ];
      expect(offenders, isEmpty, reason: 'Every export is "export \'src/...\' show A, B;" - no bare, hide or package exports.');
    });

    test('exports no generated files', () {
      expect([
        for (final match in exports)
          if (RegExp(r'\.(g|freezed)\.dart$').hasMatch(match.group(1)!)) match.group(1)!,
      ], isEmpty);
    });

    test('every exported symbol carries the gaze prefix', () {
      // Types start with Gaze, functions, providers and constants with gaze (APPS-253).
      expect(exportedSymbols().where((s) => !s.startsWith('Gaze') && !s.startsWith('gaze')), isEmpty);
    });

    test('exports no internals', () {
      // Implementation details that hosts must not depend on (APPS-249). Library tests import them from lib/src.
      const internals = {
        // keyboard
        'GazeKeyboardHardwareKeys', 'GazeTextGraphemes',
        // scrolling
        'GazeScrollableImpl', 'GazeScrollableIndicatorState',
        // snap engine helpers (the engine applies them itself)
        'distanceToRectEdge', 'rectIntersectionOverUnion', 'gazeLeftSnapFire', 'isSameSnapSpot', 'snapDwellStartMs', 'gazeSnapHopDuration',
        'GazePointerCenterDot',
        // defaults are read from GazeSettings, the plugin adapters are the defaults of GazeInteractiveState, the controller is wrapped by the state
        'gazeInteractiveDefaultClickSoundType', 'gazeInteractiveDefaultFixationRadius', 'gazeInteractiveDefaultReselectionAcceleration',
        'gazeInteractiveDefaultKeyboardFontSize', 'gazeInteractiveDefaultKeyboardIconSize', 'gazeInteractiveDefaultKeyboardUtilityFontSize',
        'gazeInteractiveDefaultKeyboardUtilityIconSize',
        'AudioplayersGazeSoundPlayer', 'SpeechToTextGazeSpeechInput', 'GazeSettingsController',
        // unused models
        'GazeSwitchButtonState', 'GazeTextPartStyleDefinitions',
        // earlier hidden internals
        'GazeShape', 'GazePointerUtil', 'KeyboardTextFieldStatus',
      };
      expect(exportedSymbols().intersection(internals), isEmpty, reason: 'Do not export implementation details; see lib/api.dart.');
    });
  });

  for (final MapEntry(key: layer, value: allowed) in _layerDependencies.entries) {
    test('$layer/ only depends on ${allowed.isEmpty ? 'itself' : allowed.join(', ')}', () {
      expect(sources().where((s) => s.path.startsWith('$layer/')), isNotEmpty);
      final offenders = [
        for (final source in sources())
          if (source.path.startsWith('$layer/'))
            for (final import in source.imports)
              if (!import.startsWith('package:'))
                if (import.contains('/')
                    ? import.split('/').first != layer && !allowed.contains(import.split('/').first)
                    : !(_layerRootFiles[layer]?.contains(import) ?? false) && !(_fileRootFiles[source.path]?.contains(import) ?? false))
                  '${source.path} -> $import',
      ];
      expect(offenders, isEmpty, reason: 'See "Layer rules" in ARCHITECTURE.md.');
    });
  }
}

/// The layers (folders under `lib/src`) each layer may import besides itself. `keyboard/` has its own tests above. The root files
/// (`gaze_interactive_state.dart`, `gaze_interactive_provider.dart`, `context.dart`) compose everything and are not restricted.
const _layerDependencies = <String, Set<String>>{
  'core': {},
  'l10n': {},
  'theme': {'core'},
  'settings': {'core'},
  'registry': {'core'},
  'routing': {'core'},
  'diagnostics': {'core'},
  'pointer': {'core'},
  'hit_test': {'core', 'diagnostics', 'registry', 'routing'},
  'snap': {'core', 'diagnostics', 'registry', 'routing', 'settings'},
  'services': {'core'},
  'widgets': {'core', 'l10n', 'snap', 'theme'},
};

/// Root files (imports without a folder) a whole layer may import.
const _layerRootFiles = <String, Set<String>>{
  'widgets': {'gaze_interactive_provider.dart', 'gaze_interactive_state.dart'},
};

/// Root files a single file may import in addition to its layer rule.
const _fileRootFiles = <String, Set<String>>{
  // The provider that plays the click sound reads the state through the root provider.
  'services/click_sound.provider.dart': {'gaze_interactive_provider.dart'},
};

/// The import [target] of [file] as a path relative to `lib/src` (package imports stay as they are).
String _resolve(File file, String target, Uri base) {
  if (target.startsWith('package:')) return target;
  final resolved = file.absolute.uri.resolve(target);
  return resolved.path.substring(base.path.length);
}
