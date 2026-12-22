import 'app_error_code.dart';

export 'app_error_code.dart';

/// Base class for app exceptions.
///
/// Pass a [code] when the user can be told what went wrong. [message] is only
/// for logs.
abstract class AppException implements Exception {
  final String? _message;
  final AppErrorCode? code;
  final dynamic originalError;

  const AppException({String? message, this.code, this.originalError})
    : _message = message;

  String get message => _message ?? code?.name ?? 'unspecified';

  @override
  String toString() => 'AppException: $message';
}

/// Authentication related exceptions
class AuthException extends AppException {
  const AuthException({super.message, super.code, super.originalError});

  @override
  String toString() => 'AuthException: $message';
}

/// Database related exceptions
class DatabaseException extends AppException {
  const DatabaseException({super.message, super.code, super.originalError});

  @override
  String toString() => 'DatabaseException: $message';
}

/// Location related exceptions
class LocationException extends AppException {
  const LocationException({super.message, super.code, super.originalError});

  @override
  String toString() => 'LocationException: $message';
}

/// Team related exceptions
class TeamException extends AppException {
  const TeamException({super.message, super.code, super.originalError});

  @override
  String toString() => 'TeamException: $message';
}

/// Task related exceptions
class TaskException extends AppException {
  const TaskException({super.message, super.code, super.originalError});

  @override
  String toString() => 'TaskException: $message';
}
