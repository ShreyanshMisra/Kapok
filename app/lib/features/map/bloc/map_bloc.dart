import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/geolocation_service.dart';
import '../../../core/utils/logger.dart';
import '../../../data/models/offline_map_region_model.dart';
import '../../../data/repositories/map_repository.dart';
import '../models/map_camera_state.dart';
import 'map_event.dart';
import 'map_state.dart';

/// Tracks what the map shows and keeps the area around the user available
/// offline.
class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc({
    required MapRepository mapRepository,
    required GeolocationService geolocationService,
  }) : _mapRepository = mapRepository,
       _geolocationService = geolocationService,
       super(const MapLoading()) {
    on<MapStarted>(_onMapStarted);
    on<MapCameraMoved>(_onCameraMoved);
    on<OfflineBubbleRefreshRequested>(_onRefreshRequested);
    on<OfflineBubbleProgressReported>(_onProgressReported);
    on<OfflineBubbleDownloadEnded>(_onDownloadEnded);
    on<MapReset>(_onMapReset);
  }

  final MapRepository _mapRepository;
  final GeolocationService _geolocationService;

  static const _refreshInterval = Duration(minutes: 5);
  static const _movementThresholdMeters = 804.672; // half a mile

  Timer? _refreshTimer;
  OfflineMapRegion? _region;
  MapCameraState? _camera;
  double? _progress;

  Future<void> _emitReady(Emitter<MapState> emit) async {
    final offline = await _mapRepository.isOfflineMode();
    emit(
      MapReady(
        region: _region,
        isOfflineMode: offline,
        lastCamera: _camera,
        downloadProgress: _progress,
      ),
    );
  }

  Future<void> _onMapStarted(MapStarted event, Emitter<MapState> emit) async {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(
      _refreshInterval,
      (_) => add(const OfflineBubbleRefreshRequested()),
    );
    _region = _mapRepository.savedRegion;
    if (_region != null) await _emitReady(emit);
    add(OfflineBubbleRefreshRequested(force: _region == null));
  }

  Future<void> _onCameraMoved(
    MapCameraMoved event,
    Emitter<MapState> emit,
  ) async {
    _camera = event.camera;
    if (state is MapReady) await _emitReady(emit);
  }

  Future<void> _onRefreshRequested(
    OfflineBubbleRefreshRequested event,
    Emitter<MapState> emit,
  ) async {
    if (!event.force && !await _needsRefresh()) return;
    try {
      final region = await _mapRepository.regionAround(
        latitude: event.targetLat,
        longitude: event.targetLon,
      );
      _region = region;
      _progress = null;
      await _emitReady(emit);
      if (!_mapRepository.supportsOfflineMaps) return;
      unawaited(_download(region));
    } catch (e) {
      Logger.map('Could not prepare the map', error: e);
      if (state is! MapReady) emit(const MapError());
    }
  }

  Future<void> _download(OfflineMapRegion region) async {
    var reported = 0.0;
    final result = await _mapRepository.download(
      region,
      onProgress: (progress) {
        // Mapbox reports every resource; the UI only needs whole percents.
        if (isClosed || progress - reported < 0.01) return;
        reported = progress;
        add(OfflineBubbleProgressReported(region: region, progress: progress));
      },
    );
    if (!isClosed) {
      add(OfflineBubbleDownloadEnded(requested: region, result: result));
    }
  }

  Future<bool> _needsRefresh() async {
    final region = _region;
    if (region == null) return true;
    if (_progress != null) return false;
    // Clear Cache deleted the download, or it failed.
    final isMissing =
        region.status == 'completed' && _mapRepository.savedRegion == null;
    if (isMissing || region.status == 'failed') {
      return !await _mapRepository.isOfflineMode();
    }
    try {
      final position = await _geolocationService.getCurrentPosition();
      final distance = _geolocationService.calculateDistance(
        startLatitude: region.centerLat,
        startLongitude: region.centerLon,
        endLatitude: position.latitude,
        endLongitude: position.longitude,
      );
      return distance >= _movementThresholdMeters;
    } catch (_) {
      // Location denied or unavailable: keep the current region.
      return false;
    }
  }

  Future<void> _onProgressReported(
    OfflineBubbleProgressReported event,
    Emitter<MapState> emit,
  ) async {
    if (!identical(event.region, _region)) return;
    _progress = event.progress;
    await _emitReady(emit);
  }

  Future<void> _onDownloadEnded(
    OfflineBubbleDownloadEnded event,
    Emitter<MapState> emit,
  ) async {
    // A newer region replaced this one while it was downloading.
    if (!identical(event.requested, _region)) return;
    _region = event.result;
    _progress = null;
    await _emitReady(emit);
  }

  Future<void> _onMapReset(MapReset event, Emitter<MapState> emit) async {
    _refreshTimer?.cancel();
    _region = null;
    _camera = null;
    _progress = null;
    emit(const MapLoading());
  }

  @override
  Future<void> close() {
    _refreshTimer?.cancel();
    return super.close();
  }
}
