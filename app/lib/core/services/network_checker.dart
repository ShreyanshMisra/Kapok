import 'dart:async';
import 'dart:io' show InternetAddress;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../utils/logger.dart';

/// The app's single source of truth for "are we online?".
///
/// connectivity_plus reports only whether a network interface is up, so on
/// mobile this also resolves a Firestore hostname. Results are cached briefly
/// because repositories ask before every operation.
class NetworkChecker {
  NetworkChecker({
    Connectivity? connectivity,
    Future<bool> Function()? probe,
    this.cacheDuration = const Duration(seconds: 8),
  }) : _connectivity = connectivity ?? Connectivity(),
       _probe = probe ?? _resolveFirestoreHost;

  static const _probeTimeout = Duration(seconds: 2);

  final Connectivity _connectivity;
  final Future<bool> Function() _probe;
  final Duration cacheDuration;

  bool _lastKnownOnline = false;
  DateTime? _checkedAt;
  Future<bool>? _inFlight;

  /// Result of the latest check, for code that can't await one.
  bool get lastKnownOnline => _lastKnownOnline;

  late final StreamController<bool> _changes = StreamController.broadcast(
    onListen: () => _interfaces ??= _connectivity.onConnectivityChanged.listen(
      (_) => unawaited(isConnected(fresh: true)),
    ),
  );
  StreamSubscription<List<ConnectivityResult>>? _interfaces;

  /// Emits whenever a check finds that the answer changed. Checks also run
  /// when a network interface goes up or down.
  Stream<bool> get onConnectivityChanged => _changes.stream;

  /// Whether the server is reachable. [fresh] skips the cached answer.
  Future<bool> isConnected({bool fresh = false}) {
    final checkedAt = _checkedAt;
    if (!fresh &&
        checkedAt != null &&
        DateTime.now().difference(checkedAt) < cacheDuration) {
      return Future.value(_lastKnownOnline);
    }
    return _inFlight ??= _check().whenComplete(() => _inFlight = null);
  }

  Future<bool> _check() async {
    var online = false;
    try {
      final interfaces = await _connectivity.checkConnectivity();
      final noInterface =
          interfaces.isEmpty ||
          interfaces.every((r) => r == ConnectivityResult.none);
      online = !noInterface && await _probe().timeout(_probeTimeout);
    } catch (e) {
      Logger.network('Connectivity check failed', error: e);
    }
    final changed = _checkedAt == null || online != _lastKnownOnline;
    _lastKnownOnline = online;
    _checkedAt = DateTime.now();
    if (changed && !_changes.isClosed) _changes.add(online);
    return online;
  }

  Future<void> dispose() async {
    await _interfaces?.cancel();
    await _changes.close();
  }

  static Future<bool> _resolveFirestoreHost() async {
    // Browsers have no DNS lookup, so an active interface is all we can know.
    if (kIsWeb) return true;
    final result = await InternetAddress.lookup('firestore.googleapis.com');
    return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
  }
}
