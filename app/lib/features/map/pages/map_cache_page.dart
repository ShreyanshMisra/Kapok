import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/kapok_logo.dart';
import '../../../data/models/offline_map_region_model.dart';
import '../../../data/repositories/map_repository.dart';
import '../../../injection_container.dart';
import '../bloc/map_bloc.dart';
import '../bloc/map_state.dart';
import '../widgets/mapbox_map_view.dart';

/// Shows the map area stored on the device.
class MapCachePage extends StatelessWidget {
  const MapCachePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final repository = sl<MapRepository>();
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        title: Text(l.mapsStoredOffline),
        centerTitle: true,
        elevation: 0,
        actions: const [KapokLogo()],
      ),
      body: !repository.supportsOfflineMaps
          ? _Message(title: l.offlineMapsNotOnWeb)
          : BlocBuilder<MapBloc, MapState>(
              builder: (context, state) {
                final progress = state is MapReady
                    ? state.downloadProgress
                    : null;
                // While a download runs, its region isn't saved yet.
                final region = progress == null
                    ? repository.savedRegion
                    : (state as MapReady).region;
                return region == null
                    ? _Message(
                        title: l.noCachedRegions,
                        body: l.downloadRegionFromMapPage,
                      )
                    : _SavedRegion(region: region, progress: progress);
              },
            ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.title, this.body});

  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(
      context,
    ).colorScheme.onSurface.withValues(alpha: 0.6);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 64, color: muted),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: muted),
            ),
            if (body case final body?) ...[
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SavedRegion extends StatelessWidget {
  const _SavedRegion({required this.region, required this.progress});

  final OfflineMapRegion region;
  final double? progress;

  static String _formatDate(DateTime date) {
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${date.year}-${pad(date.month)}-${pad(date.day)} '
        '${pad(date.hour)}:${pad(date.minute)}';
  }

  static String _formatPoint(double latitude, double longitude) =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l.cachedMapsExplanation,
          style: TextStyle(
            fontSize: 13,
            color: colors.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on, color: colors.primary),
                    const SizedBox(width: 8),
                    Text(
                      l.latestRegion,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _RegionPreview(
                  key: ValueKey((region.centerLat, region.centerLon)),
                  region: region,
                ),
                if (progress case final progress?) ...[
                  const SizedBox(height: 16),
                  LinearProgressIndicator(value: progress),
                ],
                const SizedBox(height: 16),
                _InfoRow(l.name, region.name),
                _InfoRow(
                  l.regionCenter,
                  _formatPoint(region.centerLat, region.centerLon),
                ),
                _InfoRow(
                  l.boundingBox,
                  'NE: ${_formatPoint(region.northEastLat, region.northEastLon)}\n'
                  'SW: ${_formatPoint(region.southWestLat, region.southWestLon)}',
                ),
                _InfoRow(l.zoomRange, '${region.zoomMin} - ${region.zoomMax}'),
                _InfoRow(
                  l.tiles,
                  '${region.downloadedTiles} / ${region.totalTiles}',
                ),
                _InfoRow(l.statusLabel, region.status),
                _InfoRow(l.lastSynced, _formatDate(region.lastSyncedAt)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color.withValues(alpha: 0.6),
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}

/// A still map of the region with a frame suggesting its extent.
class _RegionPreview extends StatelessWidget {
  const _RegionPreview({super.key, required this.region});

  final OfflineMapRegion region;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final center =
        '${region.centerLat.toStringAsFixed(4)}, '
        '${region.centerLon.toStringAsFixed(4)}';
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.primary, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            Positioned.fill(
              child: MapboxMapView(
                initialLatitude: region.centerLat,
                initialLongitude: region.centerLon,
                initialZoom: 13.5,
                interactive: false,
              ),
            ),
            Center(
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) => Container(
                  margin: EdgeInsets.all(constraints.maxWidth * 0.15),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    border: Border.all(color: AppColors.primary, width: 2),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(Icons.map, size: 16, color: colors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(
                          context,
                        ).cachedRegionPreview(center),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
