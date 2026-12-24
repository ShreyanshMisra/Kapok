import 'dart:async';

import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import '../models/offline_map_region_model.dart';

/// Downloads map regions into the Mapbox SDK's own store, which is where the
/// native map reads from when there is no connection. Android and iOS only:
/// Mapbox GL JS has no offline support.
class OfflineMapSource {
  OfflineMapSource({required String accessToken, required this.styleUri})
    : _accessToken = accessToken;

  final String _accessToken;
  final String styleUri;

  /// The most detailed tiles in Mapbox's street data. The map scales these up
  /// when zoomed in further.
  static const _maxTileZoom = 16;

  Future<TileStore>? _tileStore;
  Future<OfflineManager>? _offlineManager;

  Future<TileStore> get _tiles => _tileStore ??= TileStore.createDefault();
  Future<OfflineManager> get _styles =>
      _offlineManager ??= OfflineManager.create();

  /// Downloads the style and tiles for [region], replacing the previous
  /// download with the same ID. Tiles already on the device are reused.
  Future<({int loaded, int total})> download(
    OfflineMapRegion region, {
    required void Function(double progress) onProgress,
  }) async {
    MapboxOptions.setAccessToken(_accessToken);
    final tiles = await _tiles;
    // clear() leaves the quota at zero; null restores the default.
    tiles.setDiskQuota(null);

    await (await _styles).loadStylePack(
      styleUri,
      StylePackLoadOptions(
        glyphsRasterizationMode:
            GlyphsRasterizationMode.IDEOGRAPHS_RASTERIZED_LOCALLY,
        acceptExpired: true,
      ),
      null,
    );

    final result = await tiles.loadTileRegion(
      region.id,
      TileRegionLoadOptions(
        geometry: _boundsOf(region).toJson(),
        descriptorsOptions: [
          TilesetDescriptorOptions(
            styleURI: styleUri,
            minZoom: region.zoomMin,
            maxZoom: region.zoomMax < _maxTileZoom
                ? region.zoomMax
                : _maxTileZoom,
          ),
        ],
        acceptExpired: true,
        networkRestriction: NetworkRestriction.NONE,
      ),
      (progress) {
        if (progress.requiredResourceCount == 0) return;
        onProgress(
          progress.completedResourceCount / progress.requiredResourceCount,
        );
      },
    );
    return (
      loaded: result.completedResourceCount,
      total: result.requiredResourceCount,
    );
  }

  /// Deletes every downloaded map from the device.
  Future<void> clear() async {
    final tiles = await _tiles;
    for (final region in await tiles.allTileRegions()) {
      await tiles.removeRegion(region.id);
    }
    // Removed regions stay in the SDK's cache until space is needed; a zero
    // quota evicts them now.
    tiles.setDiskQuota(0);
    final styles = await _styles;
    for (final pack in await styles.allStylePacks()) {
      await styles.removeStylePack(pack.styleURI);
    }
  }

  static Polygon _boundsOf(OfflineMapRegion region) => Polygon(
    coordinates: [
      [
        Position(region.southWestLon, region.southWestLat),
        Position(region.northEastLon, region.southWestLat),
        Position(region.northEastLon, region.northEastLat),
        Position(region.southWestLon, region.northEastLat),
        Position(region.southWestLon, region.southWestLat),
      ],
    ],
  );
}
