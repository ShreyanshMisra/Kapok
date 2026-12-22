import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../../../core/utils/logger.dart';
import '../models/map_camera_state.dart';
import '../models/map_controller.dart';

@JS('mapboxgl.accessToken')
external set _accessToken(String value);

@JS('mapboxgl.Map')
extension type _JsMap._(JSObject _) implements JSObject {
  external factory _JsMap(_MapOptions options);

  external void on(String type, JSFunction listener);
  external void jumpTo(_CameraOptions options);
  external void flyTo(_CameraOptions options);
  external void resize();
  external void remove();
  external _LngLat getCenter();
  external double getZoom();
  external _ScreenPoint project(JSArray<JSNumber> lngLat);
}

extension type _MapOptions._(JSObject _) implements JSObject {
  external factory _MapOptions({
    web.HTMLElement container,
    String style,
    JSArray<JSNumber> center,
    double zoom,
    bool interactive,
  });
}

extension type _CameraOptions._(JSObject _) implements JSObject {
  external factory _CameraOptions({
    JSArray<JSNumber> center,
    double zoom,
    double duration,
  });
}

extension type _LngLat._(JSObject _) implements JSObject {
  external double get lng;
  external double get lat;
}

extension type _ScreenPoint._(JSObject _) implements JSObject {
  external double get x;
  external double get y;
}

extension type _MouseEvent._(JSObject _) implements JSObject {
  external _LngLat get lngLat;
}

/// Mapbox takes coordinates as [longitude, latitude].
JSArray<JSNumber> _lngLat(double latitude, double longitude) =>
    [longitude.toJS, latitude.toJS].toJS;

/// Shows a Mapbox GL JS map inside an HtmlElementView.
class MapboxWebController implements MapController {
  MapboxWebController({
    required String accessToken,
    required this.styleUri,
    required this.initialCamera,
    required this.interactive,
  }) : _token = accessToken {
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
      return _container = web.HTMLDivElement()
        ..style.width = '100%'
        ..style.height = '100%';
    });
  }

  final String _token;
  final String styleUri;
  final MapCameraState initialCamera;
  final bool interactive;

  void Function(MapCameraState camera)? onCameraIdle;
  VoidCallback? onMapReady;
  void Function(double latitude, double longitude)? onTap;

  static const _version = 'v3.4.0';
  static int _viewCounter = 0;
  static Future<void>? _library;

  final String _viewType = 'mapbox-view-${_viewCounter++}';
  web.HTMLDivElement? _container;
  _JsMap? _map;
  web.ResizeObserver? _resizeObserver;
  Timer? _pendingTap;
  bool _disposed = false;

  Widget buildView() => HtmlElementView(
    viewType: _viewType,
    onPlatformViewCreated: (_) => unawaited(_createMap()),
  );

  /// Loads Mapbox GL JS once for all maps. A failed load is retried by the
  /// next map.
  static Future<void> _loadLibrary() =>
      _library ??= _injectScript().catchError((Object error) {
        _library = null;
        throw error;
      });

  static Future<void> _injectScript() {
    const base = 'https://api.mapbox.com/mapbox-gl-js/$_version';
    web.document.head!.append(
      web.HTMLLinkElement()
        ..rel = 'stylesheet'
        ..href = '$base/mapbox-gl.css',
    );
    final loaded = Completer<void>();
    web.document.head!.append(
      web.HTMLScriptElement()
        ..src = '$base/mapbox-gl.js'
        ..onload = ((web.Event _) => loaded.complete()).toJS
        ..onerror = ((JSAny? _) {
          loaded.completeError(StateError('Mapbox GL JS did not load'));
        }).toJS,
    );
    return loaded.future;
  }

  Future<void> _createMap() async {
    try {
      await _loadLibrary();
    } catch (e) {
      Logger.map('The map library did not load', error: e);
      return;
    }
    final container = _container;
    if (_disposed || _map != null || container == null) return;

    _accessToken = _token;
    final map = _map = _JsMap(
      _MapOptions(
        container: container,
        style: styleUri,
        center: _lngLat(initialCamera.latitude, initialCamera.longitude),
        zoom: initialCamera.zoom,
        interactive: interactive,
      ),
    );
    map
      ..on('load', ((JSAny? _) => onMapReady?.call()).toJS)
      ..on('moveend', ((JSAny? _) => _reportCamera()).toJS)
      ..on(
        'click',
        ((_MouseEvent event) {
          _scheduleTap(event.lngLat.lat, event.lngLat.lng);
        }).toJS,
      )
      // A double click zooms, so it shouldn't count as a tap.
      ..on('dblclick', ((JSAny? _) => _pendingTap?.cancel()).toJS);

    // The map is often created before the platform view is laid out, for
    // example during a route transition, and Mapbox then falls back to a
    // 400x300 canvas. It only tracks window resizes itself.
    _resizeObserver = web.ResizeObserver(
      ((JSAny? _, JSAny? _) => _map?.resize()).toJS,
    )..observe(container);
  }

  void _scheduleTap(double latitude, double longitude) {
    _pendingTap?.cancel();
    _pendingTap = Timer(
      const Duration(milliseconds: 300),
      () => onTap?.call(latitude, longitude),
    );
  }

  void _reportCamera() {
    final map = _map;
    if (map == null) return;
    final center = map.getCenter();
    onCameraIdle?.call(
      MapCameraState(
        latitude: center.lat,
        longitude: center.lng,
        zoom: map.getZoom(),
      ),
    );
  }

  @override
  void setCenter(double latitude, double longitude, {double? zoom}) {
    final center = _lngLat(latitude, longitude);
    _map?.jumpTo(
      zoom == null
          ? _CameraOptions(center: center)
          : _CameraOptions(center: center, zoom: zoom),
    );
  }

  @override
  void flyTo(double latitude, double longitude, double zoom) => _map?.flyTo(
    _CameraOptions(
      center: _lngLat(latitude, longitude),
      zoom: zoom,
      duration: 1500,
    ),
  );

  @override
  Offset? projectToScreen(double latitude, double longitude) {
    final point = _map?.project(_lngLat(latitude, longitude));
    return point == null ? null : Offset(point.x, point.y);
  }

  void dispose() {
    _disposed = true;
    _pendingTap?.cancel();
    _resizeObserver?.disconnect();
    _map?.remove();
    _map = null;
    _container = null;
  }
}
