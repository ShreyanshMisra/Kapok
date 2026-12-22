import 'package:equatable/equatable.dart';

/// Where the map is looking.
class MapCameraState extends Equatable {
  const MapCameraState({
    required this.latitude,
    required this.longitude,
    required this.zoom,
  });

  final double latitude;
  final double longitude;
  final double zoom;

  @override
  List<Object> get props => [latitude, longitude, zoom];
}
