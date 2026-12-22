import 'dart:ui' show Offset, VoidCallback;

import 'package:flutter/widgets.dart' show SizedBox, Widget;

import '../models/map_camera_state.dart';
import '../models/map_controller.dart';

/// Stands in for the web controller in mobile builds, which never use it.
class MapboxWebController implements MapController {
  MapboxWebController({
    required String accessToken,
    required String styleUri,
    required MapCameraState initialCamera,
    required bool interactive,
  });

  void Function(MapCameraState camera)? onCameraIdle;
  VoidCallback? onMapReady;
  void Function(double latitude, double longitude)? onTap;

  Widget buildView() => const SizedBox.shrink();

  @override
  void setCenter(double latitude, double longitude, {double? zoom}) {}

  @override
  void flyTo(double latitude, double longitude, double zoom) {}

  @override
  Offset? projectToScreen(double latitude, double longitude) => null;

  void dispose() {}
}
