import 'dart:ui' show Offset;

/// Moves the map. Implemented by the web and the native controllers.
abstract interface class MapController {
  /// Moves straight to a point, keeping the zoom if [zoom] is null.
  void setCenter(double latitude, double longitude, {double? zoom});

  void flyTo(double latitude, double longitude, double zoom);

  /// Where a point is on the map widget. Web only, for drawing markers over
  /// the map; null on mobile, where Mapbox draws them.
  Offset? projectToScreen(double latitude, double longitude);
}
