import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../error/exceptions.dart';
import 'hive_service.dart';

enum LocationFailure {
  /// Switched off in Kapok's own settings.
  turnedOff,
  servicesOff,
  denied,
  deniedForever,
  unavailable,
}

class LocationUnavailableException extends LocationException {
  const LocationUnavailableException(this.reason, {super.originalError});

  final LocationFailure reason;
}

/// The device's location. Every use of it goes through here, so the Location
/// Services switch in Settings applies everywhere.
class GeolocationService {
  GeolocationService({required HiveService hive})
    : _hive = hive,
      _enabled = ValueNotifier(
        hive.getSetting<bool>(HiveService.locationEnabledKey) ?? true,
      );

  final HiveService _hive;
  final ValueNotifier<bool> _enabled;

  /// Whether the user lets Kapok use their location. The phone's own
  /// permission is separate; see [hasAccess].
  ValueListenable<bool> get enabled => _enabled;

  /// Whether location is on in Kapok and allowed by the phone. Never prompts.
  Future<bool> hasAccess() async {
    if (!_enabled.value) return false;
    try {
      final permission = await Geolocator.checkPermission();
      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (_) {
      return false;
    }
  }

  /// Turns location on, asking for the phone's permission if needed. Stays
  /// off and throws a [LocationUnavailableException] if it isn't given.
  Future<void> turnOn() async {
    await _requirePermission();
    await _setEnabled(true);
  }

  Future<void> turnOff() => _setEnabled(false);

  Future<void> _setEnabled(bool value) async {
    await _hive.storeSetting(HiveService.locationEnabledKey, value);
    _enabled.value = value;
  }

  /// The current position, asking for permission if needed. Throws a
  /// [LocationUnavailableException] if there is none within ten seconds, or
  /// if location is turned off in Settings.
  Future<Position> getCurrentPosition() async {
    if (!_enabled.value) {
      throw const LocationUnavailableException(LocationFailure.turnedOff);
    }
    await _requirePermission();
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (e) {
      throw LocationUnavailableException(
        LocationFailure.unavailable,
        originalError: e,
      );
    }
  }

  Future<void> _requirePermission() async {
    final LocationFailure? failure;
    try {
      failure = await _permissionFailure();
    } catch (e) {
      throw LocationUnavailableException(
        LocationFailure.unavailable,
        originalError: e,
      );
    }
    if (failure != null) throw LocationUnavailableException(failure);
  }

  Future<LocationFailure?> _permissionFailure() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationFailure.servicesOff;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return switch (permission) {
      LocationPermission.denied => LocationFailure.denied,
      LocationPermission.deniedForever => LocationFailure.deniedForever,
      _ => null,
    };
  }

  /// Distance in meters.
  double calculateDistance({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) => Geolocator.distanceBetween(
    startLatitude,
    startLongitude,
    endLatitude,
    endLongitude,
  );
}
