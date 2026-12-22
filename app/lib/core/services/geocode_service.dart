import 'package:geocoding/geocoding.dart';

import '../error/exceptions.dart';
import '../utils/json_map.dart';
import 'hive_service.dart';

/// Converts between addresses and coordinates. Results are cached for a day.
class GeocodeService {
  GeocodeService({required HiveService hive}) : _hive = hive;

  final HiveService _hive;

  static const _cacheLifetime = Duration(hours: 24);

  Future<String> reverseGeocode(double latitude, double longitude) async {
    final key =
        '${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}';
    final cached = _cached(key)?['address'];
    if (cached is String) return cached;

    try {
      final places = await placemarkFromCoordinates(latitude, longitude);
      final address = places.isEmpty ? '' : _format(places.first);
      if (address.isEmpty) {
        throw const LocationException(message: 'No address found');
      }
      await _store(key, {'address': address});
      return address;
    } on LocationException {
      rethrow;
    } catch (e) {
      throw LocationException(
        message: 'Reverse geocoding failed',
        originalError: e,
      );
    }
  }

  Future<({double latitude, double longitude})> forwardGeocode(
    String address,
  ) async {
    final key = 'address:${address.trim().toLowerCase()}';
    if (_cached(key) case {
      'latitude': final num latitude,
      'longitude': final num longitude,
    }) {
      return (latitude: latitude.toDouble(), longitude: longitude.toDouble());
    }

    try {
      final locations = await locationFromAddress(address);
      if (locations.isEmpty) {
        throw const LocationException(message: 'Address not found');
      }
      final Location(:latitude, :longitude) = locations.first;
      await _store(key, {'latitude': latitude, 'longitude': longitude});
      return (latitude: latitude, longitude: longitude);
    } on LocationException {
      rethrow;
    } catch (e) {
      throw LocationException(message: 'Geocoding failed', originalError: e);
    }
  }

  static String _format(Placemark place) => [
    place.street,
    place.locality,
    place.administrativeArea,
    place.postalCode,
    place.country,
  ].nonNulls.where((part) => part.isNotEmpty).join(', ');

  Map<String, dynamic>? _cached(String key) {
    final stored = _hive.geocodeBox.get(key);
    if (stored is! Map) return null;
    final savedAt = DateTime.tryParse('${stored['timestamp']}');
    if (savedAt == null ||
        DateTime.now().difference(savedAt) > _cacheLifetime) {
      return null;
    }
    return deepCastMap(stored);
  }

  Future<void> _store(String key, Map<String, Object> value) => _hive.geocodeBox
      .put(key, {...value, 'timestamp': DateTime.now().toIso8601String()});
}
