import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:kapok_app/core/services/network_checker.dart';

class _MockConnectivity extends Mock implements Connectivity {}

void main() {
  late _MockConnectivity connectivity;
  late StreamController<List<ConnectivityResult>> changes;
  late int probes;

  setUp(() {
    connectivity = _MockConnectivity();
    changes = StreamController.broadcast();
    probes = 0;
    when(
      () => connectivity.onConnectivityChanged,
    ).thenAnswer((_) => changes.stream);
    when(
      connectivity.checkConnectivity,
    ).thenAnswer((_) async => [ConnectivityResult.wifi]);
  });

  tearDown(() => changes.close());

  NetworkChecker checker({Future<bool> Function()? probe}) => NetworkChecker(
    connectivity: connectivity,
    probe:
        probe ??
        () async {
          probes++;
          return true;
        },
  );

  test('is offline without a network interface, without probing', () async {
    when(
      connectivity.checkConnectivity,
    ).thenAnswer((_) async => [ConnectivityResult.none]);

    expect(await checker().isConnected(), isFalse);
    expect(probes, 0);
  });

  test('is offline when Wi-Fi is up but the server is unreachable', () async {
    expect(await checker(probe: () async => false).isConnected(), isFalse);
    expect(
      await checker(probe: () => throw StateError('no DNS')).isConnected(),
      isFalse,
    );
  });

  test('reuses a recent answer unless a fresh one is asked for', () async {
    final network = checker();
    await network.isConnected();
    await network.isConnected();
    expect(probes, 1);

    await network.isConnected(fresh: true);
    expect(probes, 2);
    expect(network.lastKnownOnline, isTrue);
  });

  test('announces only real changes', () async {
    var online = true;
    final network = checker(probe: () async => online);
    final seen = <bool>[];
    final subscription = network.onConnectivityChanged.listen(seen.add);

    changes.add([ConnectivityResult.wifi]);
    await pumpEventQueue();
    changes.add([ConnectivityResult.mobile]);
    await pumpEventQueue();
    online = false;
    changes.add([ConnectivityResult.wifi]);
    await pumpEventQueue();

    expect(seen, [true, false]);
    await subscription.cancel();
  });
}
