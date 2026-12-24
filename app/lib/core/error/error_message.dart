import 'exceptions.dart';

/// The code explaining [error] to a user, or [fallback] for errors the app has
/// no wording for (raw Firebase, platform or programming errors). Log the raw
/// error separately.
AppErrorCode errorCodeFor(
  Object error, {
  AppErrorCode fallback = AppErrorCode.unknown,
}) => error is AppException ? error.code ?? fallback : fallback;
