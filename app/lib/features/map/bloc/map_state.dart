import 'package:equatable/equatable.dart';

import '../../../data/models/offline_map_region_model.dart';
import '../models/map_camera_state.dart';

sealed class MapState extends Equatable {
  const MapState();

  @override
  List<Object?> get props => [];
}

class MapLoading extends MapState {
  const MapLoading();
}

class MapReady extends MapState {
  const MapReady({
    this.region,
    this.isOfflineMode = false,
    this.lastCamera,
    this.downloadProgress,
  });

  final OfflineMapRegion? region;
  final bool isOfflineMode;
  final MapCameraState? lastCamera;

  /// From 0 to 1 while [region] is downloading, otherwise null.
  final double? downloadProgress;

  @override
  List<Object?> get props => [
    region,
    isOfflineMode,
    lastCamera,
    downloadProgress,
  ];
}

/// The map could not be opened at all. Failures while it is open keep
/// [MapReady].
class MapError extends MapState {
  const MapError();
}
