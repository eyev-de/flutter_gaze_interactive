//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:logger/logger.dart';

/// Where gaze diagnostics go: the host callback [onDiagnostic] or, without one, the [logger] at warning level.
class GazeDiagnosticSink {
  /// Creates a sink that falls back to [logger].
  GazeDiagnosticSink({this.logger});

  /// Fallback when [onDiagnostic] is null.
  final Logger? logger;

  /// Host callback for element errors and "gaze arrives but no element is reachable" episodes. Called rate-limited, never at gaze rate, and the
  /// messages carry no gaze coordinates.
  void Function(String message, {Object? error, StackTrace? stackTrace})? onDiagnostic;

  /// Delivers one diagnostic; a throwing host callback never breaks gaze handling.
  void emit(String message, {Object? error, StackTrace? stackTrace}) {
    final callback = onDiagnostic;
    if (callback == null) {
      logger?.w(message, error: error, stackTrace: stackTrace);
      return;
    }
    try {
      callback(message, error: error, stackTrace: stackTrace);
    } catch (_) {
      // A throwing diagnostics sink must never break gaze handling.
    }
  }
}
