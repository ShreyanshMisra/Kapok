import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

import 'exceptions.dart';

/// Strips app exceptions down to the error that caused them.
Object rootError(Object error) {
  var current = error;
  while (current is AppException && current.originalError is Object) {
    current = current.originalError as Object;
  }
  return current;
}

/// Whether the same request could succeed later without changes.
bool isTransientFailure(Object error) {
  final root = rootError(error);
  if (root is TimeoutException) return true;
  return root is FirebaseException &&
      const {
        'unavailable',
        'deadline-exceeded',
        'aborted',
        'cancelled',
        'resource-exhausted',
        'internal',
        'network-request-failed',
      }.contains(root.code);
}

/// Whether retrying can never help: the server refused the request or the
/// data can't be read.
bool isPermanentFailure(Object error) {
  final root = rootError(error);
  if (root is FirebaseException) {
    return const {
      'permission-denied',
      'not-found',
      'invalid-argument',
      'already-exists',
      'failed-precondition',
      'out-of-range',
      'unimplemented',
    }.contains(root.code);
  }
  return root is FormatException || root is TypeError || root is AppException;
}

bool isPermissionDenied(Object error) {
  final root = rootError(error);
  return root is FirebaseException && root.code == 'permission-denied';
}
