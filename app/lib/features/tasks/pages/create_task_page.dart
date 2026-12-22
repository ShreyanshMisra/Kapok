import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../../core/constants/mapbox_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/geocode_service.dart';
import '../../../core/services/geolocation_service.dart';
import '../../../core/utils/logger.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/widgets/help_overlay.dart';
import '../../../core/widgets/kapok_logo.dart';
import '../../../injection_container.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../../map/models/map_camera_state.dart';
import '../../map/models/map_controller.dart';
import '../../map/widgets/mapbox_map_view.dart';
import '../../teams/bloc/team_bloc.dart';
import '../../teams/bloc/team_event.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_state.dart';
import '../widgets/create_task_form.dart';

/// Creates a task: pick a spot on the map, then fill in the form.
class CreateTaskPage extends StatefulWidget {
  const CreateTaskPage({super.key});

  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  static const _placeZoom = 16.0;

  final _geocoder = sl<GeocodeService>();
  final _addressController = TextEditingController();
  MapController? _map;

  /// Null until the map knows where to open.
  MapCameraState? _initialCamera;
  TaskLocation? _location;
  bool _isBusy = false;

  /// Bumped by every location change, so a slow lookup for an earlier tap
  /// can't overwrite a newer one.
  int _lookup = 0;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated) {
      context.read<TeamBloc>().add(LoadUserTeams(userId: auth.user.id));
    }
    unawaited(_openAtCurrentLocation());
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _openAtCurrentLocation() async {
    setState(() => _isBusy = true);
    MapCameraState camera;
    try {
      final position = await sl<GeolocationService>().getCurrentPosition();
      camera = MapCameraState(
        latitude: position.latitude,
        longitude: position.longitude,
        zoom: _placeZoom,
      );
      unawaited(_prefillAddress(position.latitude, position.longitude));
    } on LocationUnavailableException catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      showMessage(
        context,
        l.usingDefaultLocation(switch (e.reason) {
          LocationFailure.turnedOff => l.locationTurnedOff,
          LocationFailure.servicesOff => l.locationServicesDisabled,
          LocationFailure.denied => l.locationPermissionDenied,
          LocationFailure.deniedForever =>
            l.locationPermissionDeniedPermanently,
          LocationFailure.unavailable => l.couldNotGetCurrentLocation,
        }),
      );
      camera = const MapCameraState(
        latitude: MapboxConstants.defaultLatitude,
        longitude: MapboxConstants.defaultLongitude,
        zoom: MapboxConstants.defaultZoom,
      );
    }
    if (!mounted) return;
    setState(() {
      _initialCamera = camera;
      _isBusy = false;
    });
  }

  Future<void> _prefillAddress(double latitude, double longitude) async {
    final lookup = _lookup;
    try {
      final address = await _geocoder.reverseGeocode(latitude, longitude);
      if (mounted && lookup == _lookup) _addressController.text = address;
    } catch (e) {
      Logger.map('No address for the current location', error: e);
    }
  }

  Future<void> _onMapTap(double latitude, double longitude) async {
    final lookup = ++_lookup;
    setState(() {
      _location = (latitude: latitude, longitude: longitude);
      _isBusy = true;
    });
    String address;
    try {
      address = await _geocoder.reverseGeocode(latitude, longitude);
    } catch (_) {
      address =
          '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
    }
    if (!mounted || lookup != _lookup) return;
    _addressController.text = address;
    setState(() => _isBusy = false);
    showMessage(context, AppLocalizations.of(context).locationSet(address));
  }

  Future<void> _searchAddress() async {
    final l = AppLocalizations.of(context);
    final address = _addressController.text.trim();
    if (address.isEmpty) {
      showMessage(context, l.enterAddressOrSelectOnMap);
      return;
    }
    final lookup = ++_lookup;
    setState(() => _isBusy = true);
    TaskLocation? found;
    try {
      found = await _geocoder.forwardGeocode(address);
    } catch (e) {
      Logger.map('Address not found', error: e);
    }
    if (!mounted || lookup != _lookup) return;
    setState(() {
      _isBusy = false;
      _location = found ?? _location;
    });
    if (found == null) {
      showMessage(context, l.addressNotFound);
    } else {
      _map?.setCenter(found.latitude, found.longitude, zoom: _placeZoom);
    }
  }

  void _onTaskState(BuildContext context, TaskState state) {
    if (state is TaskError) {
      showError(context, state.code);
    } else if (state is TaskCreated) {
      showMessage(
        context,
        AppLocalizations.of(context).taskCreatedNamed(state.task.title),
      );
      Navigator.of(context).pop();
    }
  }

  void _showHelp() {
    final l = AppLocalizations.of(context);
    HelpOverlay.show(
      context,
      title: l.createTask,
      tips: [
        HelpTip(
          icon: Icons.edit,
          title: l.helpTaskNameTitle,
          description: l.helpTaskNameTip,
        ),
        HelpTip(
          icon: Icons.star,
          title: l.priority,
          description: l.helpPriorityTip,
        ),
        HelpTip(
          icon: Icons.map,
          title: l.location,
          description: l.helpLocationTip,
        ),
        HelpTip(
          icon: Icons.person,
          title: l.assignment,
          description: l.helpAssignmentTip,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final camera = _initialCamera;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        title: Text(l.createTask),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l.help,
            onPressed: _showHelp,
          ),
          if (_isBusy)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          const KapokLogo(),
        ],
      ),
      body: BlocListener<TaskBloc, TaskState>(
        listener: _onTaskState,
        child: Stack(
          children: [
            Positioned.fill(
              child: camera == null
                  ? const _FindingLocation()
                  : MapboxMapView(
                      initialLatitude: camera.latitude,
                      initialLongitude: camera.longitude,
                      initialZoom: camera.zoom,
                      onMapReady: (controller) => _map = controller,
                      onTap: _onMapTap,
                    ),
            ),
            if (_location == null)
              const Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: _TapMapHint(),
              )
            else
              DraggableScrollableSheet(
                minChildSize: 0.3,
                maxChildSize: 0.9,
                // On web, keep taps on the form from also hitting the map,
                // which would move the selected location.
                builder: (context, scrollController) => PointerInterceptor(
                  child: _SheetSurface(
                    child: CreateTaskForm(
                      scrollController: scrollController,
                      addressController: _addressController,
                      location: _location,
                      onSearchAddress: _searchAddress,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FindingLocation extends StatelessWidget {
  const _FindingLocation();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFE8F4F8),
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).fetchingCurrentLocation,
            style: const TextStyle(fontSize: 16, color: Colors.black54),
          ),
        ],
      ),
    ),
  );
}

class _TapMapHint extends StatelessWidget {
  const _TapMapHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 4,
      color: theme.cardColor.withValues(alpha: 0.95),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLocalizations.of(context).tapMapToSelectLocation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rounded sheet with a drag handle.
class _SheetSurface extends StatelessWidget {
  const _SheetSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colors.onSurface.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
