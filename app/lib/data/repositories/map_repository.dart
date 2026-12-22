import 'dart:async';
import 'dart:math' as math;

import '../../core/constants/mapbox_constants.dart';
import '../../core/services/geolocation_service.dart';
import '../../core/services/hive_service.dart';
import '../../core/services/network_checker.dart';
import '../../core/utils/json_map.dart';
import '../../core/utils/logger.dart';
import '../models/offline_map_region_model.dart';
import '../sources/offline_map_source.dart';

/// Keeps one map region, around the user or a searched place, available
/// offline.
class MapRepository {
  MapRepository({
    required HiveService hive,
    required NetworkChecker networkChecker,
    required GeolocationService geolocationService,
    required OfflineMapSource? offlineMapSource,
  }) : _hive = hive,
       _networkChecker = networkChecker,
       _geolocationService = geolocationService,
       _offlineMapSource = offlineMapSource;

  final HiveService _hive;
  final NetworkChecker _networkChecker;
  final GeolocationService _geolocationService;

  /// Null on web, which can't store maps.
  final OfflineMapSource? _offlineMapSource;

  /// Bumped by every download and by [clear], so a superseded download can't
  /// save its result afterwards.
  int _generation = 0;

  static const _regionId = 'current_area';
  static const _kmPerDegree = 111.0;

  bool get supportsOfflineMaps => _offlineMapSource != null;

  Future<bool> isOfflineMode() async => !await _networkChecker.isConnected();

  /// The saved region, or null. Regions from builds before 1.0.0+5 used other
  /// IDs and pointed at tiles the map never read, so they don't count.
  OfflineMapRegion? get savedRegion {
    final stored = _hive.mapRegionsBox.get(_regionId);
    if (stored is! Map) return null;
    try {
      return OfflineMapRegion.fromJson(deepCastMap(stored));
    } catch (e) {
      Logger.map('Unreadable saved map region', error: e);
      return null;
    }
  }

  /// A region of [radiusKm] around the given point, or around the user. Falls
  /// back to the default location if theirs is unavailable, so the map still
  /// opens.
  Future<OfflineMapRegion> regionAround({
    double? latitude,
    double? longitude,
    double radiusKm = 4.8, // about 3 miles
    int zoomMin = 13,
    int zoomMax = 18,
  }) async {
    var lat = latitude;
    var lon = longitude;
    if (lat == null || lon == null) {
      try {
        final position = await _geolocationService.getCurrentPosition();
        (lat, lon) = (position.latitude, position.longitude);
      } catch (e) {
        Logger.map('Using the default map location', error: e);
        lat = MapboxConstants.defaultLatitude;
        lon = MapboxConstants.defaultLongitude;
      }
    }
    final latDelta = radiusKm / _kmPerDegree;
    final lonDelta = radiusKm / (_kmPerDegree * math.cos(lat * math.pi / 180));
    return OfflineMapRegion(
      id: _regionId,
      name: 'Current Location Region',
      centerLat: lat,
      centerLon: lon,
      zoomMin: zoomMin,
      zoomMax: zoomMax,
      northEastLat: (lat + latDelta).clamp(-90.0, 90.0),
      northEastLon: (lon + lonDelta).clamp(-180.0, 180.0),
      southWestLat: (lat - latDelta).clamp(-90.0, 90.0),
      southWestLon: (lon - lonDelta).clamp(-180.0, 180.0),
      lastSyncedAt: DateTime.now(),
      status: supportsOfflineMaps ? 'pending' : 'unsupported',
    );
  }

  /// Downloads [region], reporting progress from 0 to 1. Returns the region
  /// with its final status: 'completed', 'failed', or unchanged on web.
  Future<OfflineMapRegion> download(
    OfflineMapRegion region, {
    required void Function(double progress) onProgress,
  }) async {
    final source = _offlineMapSource;
    if (source == null) return region;
    final generation = ++_generation;
    OfflineMapRegion result;
    try {
      final (:loaded, :total) = await source.download(
        region,
        onProgress: onProgress,
      );
      result = region.copyWith(
        status: 'completed',
        downloadedTiles: loaded,
        totalTiles: total,
        lastSyncedAt: DateTime.now(),
      );
    } catch (e) {
      Logger.map('Offline map download failed', error: e);
      result = region.copyWith(status: 'failed');
    }
    if (generation == _generation) {
      await _hive.mapRegionsBox.put(_regionId, result.toJson());
    }
    return result;
  }

  /// Deletes downloaded maps, which show where the user has been.
  Future<void> clear() async {
    _generation++;
    await _hive.mapRegionsBox.clear();
    await _offlineMapSource?.clear();
  }
}
