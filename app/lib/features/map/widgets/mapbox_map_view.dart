import 'package:flutter/foundation.dart' show kIsWeb, listEquals;
import 'package:flutter/material.dart';

import '../../../core/constants/mapbox_constants.dart';
import '../../../core/services/geolocation_service.dart';
import '../../../data/models/task_model.dart';
import '../../../injection_container.dart';
import '../mobile/mapbox_mobile_controller.dart';
import '../models/map_camera_state.dart';
import '../models/map_controller.dart';
import '../web/mapbox_web_controller_stub.dart'
    if (dart.library.js_interop) '../web/mapbox_web_controller.dart';

/// A Mapbox map: GL JS on web, the native SDK on mobile.
class MapboxMapView extends StatefulWidget {
  const MapboxMapView({
    super.key,
    required this.initialLatitude,
    required this.initialLongitude,
    this.initialZoom = 16,
    this.interactive = true,
    this.onMapReady,
    this.onCameraIdle,
    this.onTap,
    this.tasks = const [],
    this.onTaskMarkerTap,
  });

  final double initialLatitude;
  final double initialLongitude;
  final double initialZoom;
  final bool interactive;
  final ValueChanged<MapController>? onMapReady;
  final ValueChanged<MapCameraState>? onCameraIdle;
  final void Function(double latitude, double longitude)? onTap;

  /// Shown as markers on mobile. On web, draw them over the map with
  /// [MapController.projectToScreen].
  final List<TaskModel> tasks;
  final ValueChanged<TaskModel>? onTaskMarkerTap;

  @override
  State<MapboxMapView> createState() => _MapboxMapViewState();
}

class _MapboxMapViewState extends State<MapboxMapView> {
  MapboxWebController? _web;
  MapboxMobileController? _mobile;
  final _locationEnabled = sl<GeolocationService>().enabled;

  @override
  void initState() {
    super.initState();
    final camera = MapCameraState(
      latitude: widget.initialLatitude,
      longitude: widget.initialLongitude,
      zoom: widget.initialZoom,
    );
    // The callbacks read `widget` when called, so they are never outdated.
    if (kIsWeb) {
      final controller = _web = MapboxWebController(
        accessToken: MapboxConstants.accessToken,
        styleUri: MapboxConstants.styleUri,
        initialCamera: camera,
        interactive: widget.interactive,
      );
      controller
        ..onMapReady = (() => _onReady(controller))
        ..onCameraIdle = _onCameraIdle
        ..onTap = _onTap;
    } else {
      final controller = _mobile = MapboxMobileController(
        accessToken: MapboxConstants.accessToken,
        styleUri: MapboxConstants.styleUri,
        initialCamera: camera,
        interactive: widget.interactive,
      );
      controller
        ..onMapReady = (() {
          _onReady(controller);
          if (mounted) controller.updateTaskMarkers(widget.tasks);
        })
        ..onCameraIdle = _onCameraIdle
        ..onTap = _onTap
        ..onTaskMarkerTap = ((task) => widget.onTaskMarkerTap?.call(task));
      _locationEnabled.addListener(_updateUserLocation);
      _updateUserLocation();
    }
  }

  void _updateUserLocation() =>
      _mobile?.setShowsUserLocation(_locationEnabled.value);

  void _onReady(MapController controller) {
    if (mounted) widget.onMapReady?.call(controller);
  }

  void _onCameraIdle(MapCameraState camera) {
    if (mounted) widget.onCameraIdle?.call(camera);
  }

  void _onTap(double latitude, double longitude) {
    if (mounted) widget.onTap?.call(latitude, longitude);
  }

  @override
  void didUpdateWidget(MapboxMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.tasks, oldWidget.tasks)) {
      _mobile?.updateTaskMarkers(widget.tasks);
    }
  }

  @override
  void dispose() {
    _locationEnabled.removeListener(_updateUserLocation);
    _web?.dispose();
    _mobile?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _web?.buildView() ?? _mobile!.buildView();
}
