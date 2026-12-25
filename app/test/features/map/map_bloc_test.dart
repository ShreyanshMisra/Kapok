import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:kapok_app/core/services/geolocation_service.dart';
import 'package:kapok_app/data/models/offline_map_region_model.dart';
import 'package:kapok_app/data/repositories/map_repository.dart';
import 'package:kapok_app/features/map/bloc/map_bloc.dart';
import 'package:kapok_app/features/map/bloc/map_event.dart';
import 'package:kapok_app/features/map/bloc/map_state.dart';

class _MockMapRepository extends Mock implements MapRepository {}

class _MockGeolocation extends Mock implements GeolocationService {}

void main() {
  OfflineMapRegion region(String status) => OfflineMapRegion(
    id: 'current_area',
    centerLat: 10,
    centerLon: 20,
    zoomMin: 13,
    zoomMax: 18,
    northEastLat: 10.05,
    northEastLon: 20.05,
    southWestLat: 9.95,
    southWestLon: 19.95,
    name: 'Around you',
    lastSyncedAt: DateTime(2026),
    totalTiles: 100,
    downloadedTiles: 0,
    status: status,
  );

  final pending = region('pending');
  final completed = region('completed');
  late _MockMapRepository repository;
  late _MockGeolocation geolocation;

  setUpAll(() => registerFallbackValue(pending));

  setUp(() {
    repository = _MockMapRepository();
    geolocation = _MockGeolocation();
    when(repository.isOfflineMode).thenAnswer((_) async => false);
    when(() => repository.supportsOfflineMaps).thenReturn(true);
    when(() => repository.savedRegion).thenReturn(null);
    when(
      () => repository.regionAround(
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
      ),
    ).thenAnswer((_) async => pending);
  });

  MapBloc build() =>
      MapBloc(mapRepository: repository, geolocationService: geolocation);

  MapReady ready(OfflineMapRegion region, {double? progress}) => MapReady(
    region: region,
    isOfflineMode: false,
    lastCamera: null,
    downloadProgress: progress,
  );

  blocTest<MapBloc, MapState>(
    'downloads the area again after Clear Cache deleted it',
    setUp: () {
      var saved = true;
      when(
        () => repository.savedRegion,
      ).thenAnswer((_) => saved ? completed : null);
      when(
        () => repository.download(any(), onProgress: any(named: 'onProgress')),
      ).thenAnswer((_) async => completed);
      when(geolocation.getCurrentPosition).thenAnswer((_) async {
        // Checked while the region was still there; it's deleted afterwards.
        saved = false;
        throw const LocationUnavailableException(LocationFailure.denied);
      });
    },
    build: build,
    act: (bloc) async {
      bloc.add(const MapStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const OfflineBubbleRefreshRequested());
    },
    wait: const Duration(milliseconds: 50),
    verify: (_) => verify(
      () => repository.download(any(), onProgress: any(named: 'onProgress')),
    ).called(1),
  );

  blocTest<MapBloc, MapState>(
    'shows the saved region without waiting for a location',
    setUp: () {
      when(() => repository.savedRegion).thenReturn(completed);
      when(
        geolocation.getCurrentPosition,
      ).thenThrow(const LocationUnavailableException(LocationFailure.denied));
    },
    build: build,
    act: (bloc) => bloc.add(const MapStarted()),
    expect: () => [ready(completed)],
    verify: (_) => verifyNever(
      () => repository.download(any(), onProgress: any(named: 'onProgress')),
    ),
  );

  blocTest<MapBloc, MapState>(
    'downloads the area on first use and reports progress',
    setUp: () =>
        when(
          () =>
              repository.download(any(), onProgress: any(named: 'onProgress')),
        ).thenAnswer((call) async {
          final report =
              call.namedArguments[#onProgress] as void Function(double);
          report(0.4);
          await pumpEventQueue();
          return completed;
        }),
    build: build,
    act: (bloc) => bloc.add(const MapStarted()),
    wait: const Duration(milliseconds: 50),
    expect: () => [
      ready(pending),
      ready(pending, progress: 0.4),
      ready(completed),
    ],
  );

  blocTest<MapBloc, MapState>(
    'never downloads on web',
    setUp: () => when(() => repository.supportsOfflineMaps).thenReturn(false),
    build: build,
    act: (bloc) => bloc.add(const MapStarted()),
    expect: () => [ready(pending)],
    verify: (_) => verifyNever(
      () => repository.download(any(), onProgress: any(named: 'onProgress')),
    ),
  );
}
