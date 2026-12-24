import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Diagnostic logging, printed only in debug builds.
///
/// Log IDs and failures, never emails, names or task contents.
abstract final class Logger {
  static void auth(String message, {Object? error}) =>
      _log('AUTH', message, error: error);

  static void network(String message, {Object? error}) =>
      _log('NETWORK', message, error: error);

  static void firebase(String message, {Object? error}) =>
      _log('FIREBASE', message, error: error);

  static void hive(String message, {Object? error}) =>
      _log('HIVE', message, error: error);

  static void sync(String message, {Object? error}) =>
      _log('SYNC', message, error: error);

  static void team(String message, {Object? error}) =>
      _log('TEAM', message, error: error);

  static void task(String message, {Object? error}) =>
      _log('TASK', message, error: error);

  static void map(String message, {Object? error}) =>
      _log('MAP', message, error: error);

  static void error(
    String message, {
    String tag = 'APP',
    Object? error,
    StackTrace? stackTrace,
  }) => _log(tag, message, error: error, stackTrace: stackTrace);

  static void _log(
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode) return;
    final detail = error == null ? message : '$message: $error';
    // developer.log reaches only an attached debugger, so print as well.
    developer.log(message, name: tag, error: error, stackTrace: stackTrace);
    debugPrint('[$tag] $detail');
    if (stackTrace != null) debugPrintStack(stackTrace: stackTrace);
  }
}
