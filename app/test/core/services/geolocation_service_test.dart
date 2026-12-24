import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:kapok_app/core/services/geolocation_service.dart';
import 'package:kapok_app/core/services/hive_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _MockPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements GeolocatorPlatform {}

Matcher _failsWith(LocationFailure reason) => throwsA(
  isA<LocationUnavailableException>().having((e) => e.reason, 'reason', reason),
);

void main() {
  late Directory directory;
  late HiveService hive;
  late _MockPlatform platform;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('kapok_location');
    Hive.init(directory.path);
    hive = HiveService();
    await hive.openBoxes();
    platform = _MockPlatform();
    GeolocatorPlatform.instance = platform;
    when(platform.isLocationServiceEnabled).thenAnswer((_) async => true);
    when(
      platform.checkPermission,
    ).thenAnswer((_) async => LocationPermission.whileInUse);
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('turning location off stops every lookup and is remembered', () async {
    await GeolocationService(hive: hive).turnOff();

    final reopened = GeolocationService(hive: hive);
    expect(reopened.enabled.value, isFalse);
    expect(await reopened.hasAccess(), isFalse);
    await expectLater(
      reopened.getCurrentPosition(),
      _failsWith(LocationFailure.turnedOff),
    );
    verifyNever(platform.checkPermission);
  });

  test('Clear Cache keeps the choice', () async {
    await GeolocationService(hive: hive).turnOff();
    await hive.clearCache();
    expect(GeolocationService(hive: hive).enabled.value, isFalse);
  });

  test('stays off when the phone refuses permission', () async {
    final service = GeolocationService(hive: hive);
    await service.turnOff();
    when(
      platform.checkPermission,
    ).thenAnswer((_) async => LocationPermission.deniedForever);

    await expectLater(
      service.turnOn(),
      _failsWith(LocationFailure.deniedForever),
    );
    expect(service.enabled.value, isFalse);
  });

  test('turning it on asks for permission and tells listeners', () async {
    final service = GeolocationService(hive: hive);
    await service.turnOff();
    when(
      platform.checkPermission,
    ).thenAnswer((_) async => LocationPermission.denied);
    when(
      platform.requestPermission,
    ).thenAnswer((_) async => LocationPermission.whileInUse);
    final changes = <bool>[];
    service.enabled.addListener(() => changes.add(service.enabled.value));

    await service.turnOn();

    expect(changes, [true]);
    verify(platform.requestPermission).called(1);
  });
}
