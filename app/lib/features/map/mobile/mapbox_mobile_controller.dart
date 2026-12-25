// The replacements for the deprecated Mapbox calls below (tapEvents, viewport,
// addInteraction) order taps differently, so switching needs testing on a
// device.
// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/task_model.dart';
import '../../../core/utils/logger.dart';
import '../../../core/utils/text_utils.dart';
import '../models/map_camera_state.dart';
import '../models/map_controller.dart';

/// Marker icon names for different priorities/states
class _MarkerIcons {
  static const String high = 'marker-high';
  static const String medium = 'marker-medium';
  static const String low = 'marker-low';
  static const String completed = 'marker-completed';
}

/// Mobile-specific controller that uses the native Mapbox Maps SDK.
class MapboxMobileController implements MapController {
  MapboxMobileController({
    required this.accessToken,
    required this.styleUri,
    required this.initialCamera,
    required this.interactive,
  });

  final String accessToken;
  final String styleUri;
  final MapCameraState initialCamera;
  final bool interactive;

  void Function(MapCameraState camera)? onCameraIdle;
  VoidCallback? onMapReady;
  void Function(double latitude, double longitude)? onTap;
  void Function(TaskModel task)? onTaskMarkerTap;

  MapboxMap? _mapboxMap;
  PointAnnotationManager? _taskAnnotationManager;
  final Map<String, TaskModel> _taskAnnotationMap = {};
  bool _annotationListenerAdded = false;
  bool _markerImagesRegistered = false;

  /// The last marker update. Updates run one after another, since two at once
  /// would leave duplicate markers.
  Future<void> _markerUpdate = Future.value();

  static const Color _activeMarkerColor = AppColors.primary;
  static const Color _completedColor = Color(0xFF808080);

  /// Sets the MapboxMap instance from the widget callback
  void setMapboxMap(MapboxMap map) {
    _mapboxMap = map;
    unawaited(_initializeMap(map));
  }

  /// The page can close while this runs, so check [map] after each await.
  Future<void> _initializeMap(MapboxMap map) async {
    try {
      await _setUp(map);
    } catch (e) {
      Logger.map('Could not set up the map', error: e);
    }
    if (_mapboxMap == map) onMapReady?.call();
  }

  Future<void> _setUp(MapboxMap map) async {
    await map.setCamera(
      CameraOptions(
        center: Point(
          coordinates: Position(
            initialCamera.longitude,
            initialCamera.latitude,
          ),
        ),
        zoom: initialCamera.zoom,
      ),
    );

    await _updateUserLocationDisplay();

    // Register custom marker images for task pins
    await _registerMarkerImages();
    if (_mapboxMap != map) return;

    // Create annotation manager for task markers
    final manager = await map.annotations.createPointAnnotationManager();
    if (_mapboxMap != map) return;
    _taskAnnotationManager = manager;

    // Set up tap listener for annotations ONCE during initialization
    // The listener references _taskAnnotationMap which is updated when markers change
    if (!_annotationListenerAdded && _taskAnnotationManager != null) {
      _taskAnnotationManager!.addOnPointAnnotationClickListener(
        _AnnotationClickListener(
          taskAnnotationMap: _taskAnnotationMap,
          onTaskTap: (task) => onTaskMarkerTap?.call(task),
        ),
      );
      _annotationListenerAdded = true;
    }

    // Set up interaction settings
    _updateInteractionSettings();
  }

  /// Images added before the style loaded can be lost with the old style.
  Future<void> _onStyleLoaded() {
    _markerImagesRegistered = false;
    return _registerMarkerImages();
  }

  bool _showsUserLocation = true;

  /// Shows or hides the user's position on the map.
  Future<void> setShowsUserLocation(bool value) async {
    _showsUserLocation = value;
    await _updateUserLocationDisplay();
  }

  Future<void> _updateUserLocationDisplay() async {
    if (_mapboxMap == null) return;

    try {
      await _mapboxMap!.location.updateSettings(
        LocationComponentSettings(
          enabled: _showsUserLocation,
          pulsingEnabled: _showsUserLocation,
          pulsingColor: 0xFF4285F4, // Google Blue color
          showAccuracyRing: _showsUserLocation,
          puckBearingEnabled: _showsUserLocation,
        ),
      );
    } catch (e) {
      Logger.map('Error updating user location display', error: e);
    }
  }

  /// Register custom marker images with the map style
  Future<void> _registerMarkerImages() async {
    if (_mapboxMap == null || _markerImagesRegistered) return;

    // Create marker images for each priority with star counts. If one fails,
    // the next marker update tries again.
    final added = [
      await _addMarkerImage(
        _MarkerIcons.high,
        _activeMarkerColor,
        Icons.star,
        starCount: 3,
      ),
      await _addMarkerImage(
        _MarkerIcons.medium,
        _activeMarkerColor,
        Icons.star,
        starCount: 2,
      ),
      await _addMarkerImage(
        _MarkerIcons.low,
        _activeMarkerColor,
        Icons.star,
        starCount: 1,
      ),
      await _addMarkerImage(
        _MarkerIcons.completed,
        _completedColor,
        Icons.check_circle,
        starCount: 0,
      ),
    ];
    _markerImagesRegistered = !added.contains(false);
  }

  /// Draws a marker image and adds it to the map. Returns whether that worked.
  Future<bool> _addMarkerImage(
    String name,
    Color color,
    IconData icon, {
    int starCount = 0,
  }) async {
    try {
      final imageData = await _createMarkerImageData(
        color,
        icon,
        starCount: starCount,
      );
      final map = _mapboxMap;
      if (imageData == null || map == null) return false;
      await map.style.addStyleImage(
        name,
        2.0, // pixel ratio for retina displays
        MbxImage(width: 64, height: 80, data: imageData),
        false, // sdf (signed distance field) - false for regular images
        [], // stretch X ranges
        [], // stretch Y ranges
        null, // content insets
      );
      return true;
    } catch (e) {
      Logger.map('Error adding marker image $name', error: e);
      return false;
    }
  }

  /// Create marker image data as bytes
  Future<Uint8List?> _createMarkerImageData(
    Color color,
    IconData icon, {
    int starCount = 0,
  }) async {
    try {
      // Create a picture recorder to draw the marker
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      const width = 64.0;
      const height = 80.0;
      const pinRadius = 28.0;
      const pinCenterY = 28.0;

      // Draw shadow
      final shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

      // Shadow for circle
      canvas.drawCircle(
        const Offset(width / 2 + 2, pinCenterY + 2),
        pinRadius - 2,
        shadowPaint,
      );

      // Shadow for pin point
      final shadowPath = Path()
        ..moveTo(width / 2 + 2, height - 2)
        ..lineTo(width / 2 - 8 + 2, pinCenterY + pinRadius * 0.7 + 2)
        ..lineTo(width / 2 + 8 + 2, pinCenterY + pinRadius * 0.7 + 2)
        ..close();
      canvas.drawPath(shadowPath, shadowPaint);

      // Draw white border/background
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        const Offset(width / 2, pinCenterY),
        pinRadius,
        borderPaint,
      );

      // Draw pin point with white background
      final pinPath = Path()
        ..moveTo(width / 2, height - 4)
        ..lineTo(width / 2 - 10, pinCenterY + pinRadius * 0.7)
        ..lineTo(width / 2 + 10, pinCenterY + pinRadius * 0.7)
        ..close();
      canvas.drawPath(pinPath, borderPaint);

      // Draw colored circle
      final colorPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        const Offset(width / 2, pinCenterY),
        pinRadius - 3,
        colorPaint,
      );

      // Draw colored pin point
      final colorPinPath = Path()
        ..moveTo(width / 2, height - 7)
        ..lineTo(width / 2 - 7, pinCenterY + pinRadius * 0.65)
        ..lineTo(width / 2 + 7, pinCenterY + pinRadius * 0.65)
        ..close();
      canvas.drawPath(colorPinPath, colorPaint);

      // Draw icon or stars in center
      if (starCount > 0) {
        // Draw star characters for priority level
        final starPainter = TextPainter(
          text: TextSpan(
            text: '★' * starCount,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        starPainter.layout();
        starPainter.paint(
          canvas,
          Offset(
            (width - starPainter.width) / 2,
            pinCenterY - starPainter.height / 2,
          ),
        );
      } else {
        final iconPainter = TextPainter(
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              fontSize: 24,
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              color: Colors.white,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        iconPainter.layout();
        iconPainter.paint(
          canvas,
          Offset(
            (width - iconPainter.width) / 2,
            pinCenterY - iconPainter.height / 2,
          ),
        );
      }

      // Convert to image
      final picture = recorder.endRecording();
      final image = await picture.toImage(width.toInt(), height.toInt());
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      return byteData?.buffer.asUint8List();
    } catch (e) {
      Logger.map('Error creating marker image', error: e);
      return null;
    }
  }

  @override
  void setCenter(double latitude, double longitude, {double? zoom}) =>
      _fly(latitude, longitude, zoom, const Duration(milliseconds: 500));

  @override
  void flyTo(double latitude, double longitude, double zoom) =>
      _fly(latitude, longitude, zoom, const Duration(milliseconds: 500));

  void _fly(
    double latitude,
    double longitude,
    double? zoom,
    Duration duration,
  ) {
    _mapboxMap?.flyTo(
      CameraOptions(
        center: Point(coordinates: Position(longitude, latitude)),
        zoom: zoom,
      ),
      MapAnimationOptions(duration: duration.inMilliseconds),
    );
  }

  @override
  Offset? projectToScreen(double latitude, double longitude) => null;

  /// Gets current camera state from the map
  Future<MapCameraState?> getCurrentCamera() async {
    if (_mapboxMap == null) return null;
    try {
      final camera = await _mapboxMap!.getCameraState();
      final center = camera.center;
      return MapCameraState(
        latitude: center.coordinates.lat.toDouble(),
        longitude: center.coordinates.lng.toDouble(),
        zoom: camera.zoom,
      );
    } catch (e) {
      Logger.map('Error getting current camera', error: e);
      return null;
    }
  }

  /// Updates task markers on the map using native Mapbox annotations
  Future<void> updateTaskMarkers(List<TaskModel> tasks) =>
      _markerUpdate = _markerUpdate.then((_) => _replaceMarkers(tasks));

  Future<void> _replaceMarkers(List<TaskModel> tasks) async {
    if (_mapboxMap == null || _taskAnnotationManager == null) return;

    // Ensure marker images are registered before adding markers
    if (!_markerImagesRegistered) {
      await _registerMarkerImages();
    }

    try {
      // Clear existing annotations
      await _taskAnnotationManager!.deleteAll();
      _taskAnnotationMap.clear();

      // Note: The tap listener is set up once in _initializeMap()
      // It references _taskAnnotationMap which we update below

      // Create new annotations for each task
      final annotationOptions = <PointAnnotationOptions>[];

      for (final task in tasks) {
        // Determine icon and text color based on priority/status
        String iconImage;
        int textColor;

        if (task.status.value == 'completed') {
          iconImage = _MarkerIcons.completed;
          textColor = 0xFF808080;
        } else if (task.priority.value == 'high') {
          iconImage = _MarkerIcons.high;
          textColor = 0xFF013576;
        } else if (task.priority.value == 'medium') {
          iconImage = _MarkerIcons.medium;
          textColor = 0xFF013576;
        } else {
          iconImage = _MarkerIcons.low;
          textColor = 0xFF013576;
        }

        annotationOptions.add(
          PointAnnotationOptions(
            geometry: Point(
              coordinates: Position(
                task.geoLocation.longitude,
                task.geoLocation.latitude,
              ),
            ),
            iconImage: iconImage,
            iconSize: 0.6, // Scale down the 64x80 image
            iconAnchor: IconAnchor.BOTTOM, // Anchor at bottom of pin
            textField: task.title.characters.length > 20
                ? task.title.truncated(17)
                : task.title,
            textSize: 11.0,
            textOffset: [0.0, 0.5], // Position text below the pin
            textAnchor: TextAnchor.TOP,
            textColor: textColor,
            textHaloColor: 0xFFFFFFFF,
            textHaloWidth: 2.0,
          ),
        );
      }

      if (annotationOptions.isNotEmpty) {
        final annotations = await _taskAnnotationManager!.createMulti(
          annotationOptions,
        );

        // Map annotation IDs to tasks for tap handling
        for (int i = 0; i < annotations.length && i < tasks.length; i++) {
          final annotation = annotations[i];
          if (annotation != null) {
            _taskAnnotationMap[annotation.id] = tasks[i];
          }
        }
      }
    } catch (e) {
      Logger.map('Error updating task markers', error: e);
    }
  }

  void _updateInteractionSettings() {
    if (_mapboxMap == null) return;
    try {
      _mapboxMap!.gestures.updateSettings(
        GesturesSettings(
          scrollEnabled: interactive,
          rotateEnabled: interactive,
          pitchEnabled: interactive,
          doubleTapToZoomInEnabled: interactive,
          doubleTouchToZoomOutEnabled: interactive,
          quickZoomEnabled: interactive,
          pinchToZoomEnabled: interactive,
          pinchPanEnabled: interactive,
        ),
      );
    } catch (e) {
      Logger.map('Error updating interaction settings', error: e);
    }
  }

  void dispose() {
    _pendingTap?.cancel();
    _taskAnnotationManager = null;
    _taskAnnotationMap.clear();
    _annotationListenerAdded = false;
    _mapboxMap = null;
  }

  Timer? _pendingTap;

  /// Builds the native MapWidget
  Widget buildView() {
    // Set the access token before creating the map
    MapboxOptions.setAccessToken(accessToken);

    return MapWidget(
      cameraOptions: CameraOptions(
        center: Point(
          coordinates: Position(
            initialCamera.longitude,
            initialCamera.latitude,
          ),
        ),
        zoom: initialCamera.zoom,
      ),
      styleUri: styleUri,
      onMapCreated: setMapboxMap,
      onStyleLoadedListener: (_) => unawaited(_onStyleLoaded()),
      onMapIdleListener: (mapIdleEventData) async {
        final currentCamera = await getCurrentCamera();
        if (currentCamera != null) {
          onCameraIdle?.call(currentCamera);
        }
      },
      onTapListener: (context) {
        // A double tap zooms, so it shouldn't count as a tap.
        final isSecondTap = _pendingTap?.isActive ?? false;
        _pendingTap?.cancel();
        if (isSecondTap) return;
        final coordinates = context.point.coordinates;
        _pendingTap = Timer(
          const Duration(milliseconds: 300),
          () => onTap?.call(
            coordinates.lat.toDouble(),
            coordinates.lng.toDouble(),
          ),
        );
      },
    );
  }
}

/// Listener for annotation clicks to handle task marker taps
class _AnnotationClickListener extends OnPointAnnotationClickListener {
  final Map<String, TaskModel> taskAnnotationMap;
  final void Function(TaskModel task)? onTaskTap;

  _AnnotationClickListener({
    required this.taskAnnotationMap,
    required this.onTaskTap,
  });

  @override
  void onPointAnnotationClick(PointAnnotation annotation) {
    final task = taskAnnotationMap[annotation.id];
    if (task != null && onTaskTap != null) {
      onTaskTap!(task);
    }
  }
}
