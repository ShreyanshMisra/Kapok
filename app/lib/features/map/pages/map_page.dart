import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/mapbox_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/geolocation_service.dart';
import '../../../core/services/place_search_service.dart';
import '../../../core/utils/logger.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/widgets/kapok_logo.dart';
import '../../../data/models/task_model.dart';
import '../../../injection_container.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../../tasks/bloc/task_bloc.dart';
import '../bloc/map_bloc.dart';
import '../bloc/map_event.dart';
import '../bloc/map_state.dart';
import '../models/map_camera_state.dart';
import '../models/map_controller.dart';
import '../widgets/map_filter.dart';
import '../widgets/map_pin.dart';
import '../widgets/map_search_bar.dart';
import '../widgets/mapbox_map_view.dart';
import '../widgets/task_preview_sheet.dart';

/// Map of the user's surroundings with a marker for every task in TaskBloc,
/// which the tasks page keeps loaded.
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  static const _overviewZoom = 15.0;
  static const _searchResultZoom = 14.0;

  final _geolocation = sl<GeolocationService>();
  MapController? _map;
  MapCameraState? _userLocation;
  MapFilter _filter = (status: null, priority: null);

  @override
  void initState() {
    super.initState();
    context.read<MapBloc>().add(const MapStarted());
    unawaited(_findUser());
  }

  Future<void> _findUser() async {
    try {
      final position = await _geolocation.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _userLocation = MapCameraState(
          latitude: position.latitude,
          longitude: position.longitude,
          zoom: _overviewZoom,
        );
      });
    } catch (e) {
      Logger.map('Opening the map without a location', error: e);
    }
  }

  Future<void> _goToCurrentLocation() async {
    try {
      final position = await _geolocation.getCurrentPosition();
      _map?.flyTo(position.latitude, position.longitude, _overviewZoom);
    } catch (e) {
      Logger.map('Could not get current location', error: e);
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      final turnedOff =
          e is LocationUnavailableException &&
          e.reason == LocationFailure.turnedOff;
      showMessage(
        context,
        turnedOff ? l.locationTurnedOff : l.couldNotGetYourLocation,
      );
    }
  }

  /// Shows a searched place and keeps the area around it available offline.
  void _goToPlace(PlaceResult place) {
    _map?.flyTo(place.latitude, place.longitude, _searchResultZoom);
    context.read<MapBloc>().add(
      OfflineBubbleRefreshRequested(
        force: true,
        targetLat: place.latitude,
        targetLon: place.longitude,
      ),
    );
  }

  void _previewTask(TaskModel task) {
    showTaskPreview(
      context,
      task: task,
      onOpen: () {
        final auth = context.read<AuthBloc>().state;
        Navigator.of(context).pushNamed(
          AppRouter.taskDetail,
          arguments: {
            'task': task,
            'currentUserId': auth is AuthAuthenticated ? auth.user.id : '',
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final appBarTheme = Theme.of(context).appBarTheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: appBarTheme.backgroundColor,
        elevation: 0,
        foregroundColor: appBarTheme.foregroundColor,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: Text(l.map),
        actions: [
          IconButton(
            icon: const Icon(Icons.storage),
            tooltip: l.viewOfflineMaps,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRouter.mapCache),
          ),
          const KapokLogo(),
        ],
      ),
      body: BlocConsumer<MapBloc, MapState>(
        listener: (context, state) {
          if (state is MapError) showMessage(context, l.mapLoadFailed);
          // The map widget, and with it the controller, is gone.
          if (state is! MapReady) _map = null;
        },
        builder: (context, state) => switch (state) {
          MapLoading() => const _LoadingMap(),
          MapError() => const _MapFailed(),
          MapReady() => _buildMap(context, state),
        },
      ),
    );
  }

  /// Where the map opens. Later changes don't move it.
  MapCameraState _initialCamera(MapReady state) {
    final region = state.region;
    return state.lastCamera ??
        _userLocation ??
        (region != null
            ? MapCameraState(
                latitude: region.centerLat,
                longitude: region.centerLon,
                zoom: region.zoomMax.toDouble(),
              )
            : const MapCameraState(
                latitude: MapboxConstants.defaultLatitude,
                longitude: MapboxConstants.defaultLongitude,
                zoom: MapboxConstants.defaultZoom,
              ));
  }

  Widget _buildMap(BuildContext context, MapReady state) {
    final colors = Theme.of(context).colorScheme;
    final camera = _initialCamera(state);
    final tasks = context
        .watch<TaskBloc>()
        .state
        .tasks
        .where(_filter.matches)
        .toList();

    return Stack(
      children: [
        Positioned.fill(
          child: MapboxMapView(
            initialLatitude: camera.latitude,
            initialLongitude: camera.longitude,
            initialZoom: camera.zoom,
            tasks: tasks,
            onTaskMarkerTap: _previewTask,
            onMapReady: (controller) => setState(() => _map = controller),
            // The new state also rebuilds the web markers where the map is now.
            onCameraIdle: (camera) =>
                context.read<MapBloc>().add(MapCameraMoved(camera)),
          ),
        ),
        // On mobile, Mapbox draws the markers.
        if (kIsWeb)
          for (final task in tasks) ?_buildWebMarker(task),
        Positioned(
          top: 16,
          left: 16,
          child: Card(
            color: colors.surface.withValues(alpha: 0.95),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Icon(Icons.my_location, color: colors.primary),
              tooltip: AppLocalizations.of(context).currentLocation,
              onPressed: _goToCurrentLocation,
            ),
          ),
        ),
        Positioned(
          top: 16,
          left: 64,
          right: 16,
          child: PointerInterceptor(
            child: MapSearchBar(
              search: sl<PlaceSearchService>().search,
              onSelected: _goToPlace,
            ),
          ),
        ),
        // Above the home page's create-task button.
        Positioned(
          bottom: 96,
          right: 16,
          child: MapFilterButton(
            filter: _filter,
            onChanged: (filter) => setState(() => _filter = filter),
          ),
        ),
      ],
    );
  }

  Widget? _buildWebMarker(TaskModel task) {
    final tip = _map?.projectToScreen(task.latitude, task.longitude);
    if (tip == null) return null;
    return Positioned(
      key: ValueKey(task.id),
      left: tip.dx - 20,
      top: tip.dy - 50,
      child: MapPin(task: task, onTap: () => _previewTask(task)),
    );
  }
}

class _LoadingMap extends StatelessWidget {
  const _LoadingMap();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(AppLocalizations.of(context).loadingMapForYourLocation),
      ],
    ),
  );
}

class _MapFailed extends StatelessWidget {
  const _MapFailed();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: AppColors.error),
          const SizedBox(height: 16),
          Text(
            l.mapLoadFailed,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.error,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => context.read<MapBloc>().add(
              const OfflineBubbleRefreshRequested(force: true),
            ),
            icon: const Icon(Icons.location_on),
            label: Text(l.refreshOfflineRegion),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
