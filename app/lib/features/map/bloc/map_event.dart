import 'package:equatable/equatable.dart';

import '../../../data/models/offline_map_region_model.dart';
import '../models/map_camera_state.dart';

sealed class MapEvent extends Equatable {
  const MapEvent();

  @override
  List<Object?> get props => [];
}

class MapStarted extends MapEvent {
  const MapStarted();
}

/// The camera settled after the user moved the map.
class MapCameraMoved extends MapEvent {
  const MapCameraMoved(this.camera);

  final MapCameraState camera;

  @override
  List<Object> get props => [camera];
}

/// Updates the offline region. Without [force] this happens only if the user
/// has moved away from the current one, its download failed or it was deleted.
class OfflineBubbleRefreshRequested extends MapEvent {
  const OfflineBubbleRefreshRequested({
    this.force = false,
    this.targetLat,
    this.targetLon,
  });

  final bool force;
  final double? targetLat;
  final double? targetLon;

  @override
  List<Object?> get props => [force, targetLat, targetLon];
}

class OfflineBubbleProgressReported extends MapEvent {
  const OfflineBubbleProgressReported({
    required this.region,
    required this.progress,
  });

  final OfflineMapRegion region;
  final double progress;

  @override
  List<Object> get props => [region, progress];
}

/// The download ended; [region] has its final status.
class OfflineBubbleDownloadEnded extends MapEvent {
  const OfflineBubbleDownloadEnded({
    required this.requested,
    required this.result,
  });

  final OfflineMapRegion requested;
  final OfflineMapRegion result;

  @override
  List<Object> get props => [requested, result];
}

/// Clears the map when the user signs out.
class MapReset extends MapEvent {
  const MapReset();
}
