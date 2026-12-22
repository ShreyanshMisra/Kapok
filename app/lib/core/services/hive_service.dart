import 'package:hive_flutter/hive_flutter.dart';

import '../utils/json_map.dart';

/// Opens the Hive boxes and stores raw records in them. HiveSource adds the
/// typed cache on top.
class HiveService {
  static const themeModeKey = 'theme_mode';
  static const languageKey = 'language_code';
  static const locationEnabledKey = 'location_enabled';
  static const onboardingCompletedKey = 'onboarding_completed';
  static const firstLoginKeyPrefix = 'has_logged_in_before_';
  static const analyticsEnabledKey = 'analytics_enabled';
  static const crashReportingEnabledKey = 'crash_reporting_enabled';

  /// Settings that are choices rather than cached data; Clear Cache keeps them.
  static const _preferenceKeys = {
    themeModeKey,
    languageKey,
    locationEnabledKey,
    onboardingCompletedKey,
    analyticsEnabledKey,
    crashReportingEnabledKey,
  };

  late final Box usersBox;
  late final Box teamsBox;
  late final Box tasksBox;
  late final Box settingsBox;

  /// Changes waiting to be uploaded; see SyncService.
  late final Box syncBox;

  /// Changes the server refused, kept so the user can be told and can retry.
  late final Box failedSyncBox;

  late final Box mapRegionsBox;
  late final Box geocodeBox;

  Future<void> initialize() async {
    await Hive.initFlutter();
    await openBoxes();
    // Map tiles saved by builds before 1.0.0+5, which nothing reads anymore.
    await Hive.deleteBoxFromDisk('offline_map_tiles');
  }

  /// Opens every box. Separate from [initialize] so tests can use a temporary
  /// Hive directory.
  Future<void> openBoxes() async {
    usersBox = await Hive.openBox('users');
    teamsBox = await Hive.openBox('teams');
    tasksBox = await Hive.openBox('tasks');
    settingsBox = await Hive.openBox('settings');
    syncBox = await Hive.openBox('sync');
    failedSyncBox = await Hive.openBox('sync_failed');
    mapRegionsBox = await Hive.openBox('offline_map_regions');
    geocodeBox = await Hive.openBox('geocode_cache');
  }

  /// Hive returns nested maps as `Map<dynamic, dynamic>` after a restart, so
  /// every record read goes through [deepCastMap].
  Map<String, dynamic>? _read(Box box, String key) {
    final value = box.get(key);
    return value is Map ? deepCastMap(value) : null;
  }

  Map<String, dynamic>? getUser(String id) => _read(usersBox, id);
  Future<void> storeUser(String id, Map<String, dynamic> data) =>
      usersBox.put(id, data);

  Map<String, dynamic>? getTeam(String id) => _read(teamsBox, id);
  Future<void> storeTeam(String id, Map<String, dynamic> data) =>
      teamsBox.put(id, data);

  Map<String, dynamic>? getTask(String id) => _read(tasksBox, id);
  Future<void> storeTask(String id, Map<String, dynamic> data) =>
      tasksBox.put(id, data);
  Future<void> deleteTask(String id) => tasksBox.delete(id);

  T? getSetting<T>(String key) {
    final value = settingsBox.get(key);
    return value is T ? value : null;
  }

  Future<void> storeSetting(String key, Object? value) =>
      settingsBox.put(key, value);
  Future<void> deleteSetting(String key) => settingsBox.delete(key);

  /// Removes everything tied to the signed-in account, so the next person on
  /// a shared device can't see it. Preferences stay.
  Future<void> clearUserData() async {
    for (final box in [
      usersBox,
      teamsBox,
      tasksBox,
      syncBox,
      failedSyncBox,
      mapRegionsBox,
      geocodeBox,
    ]) {
      await box.clear();
    }
  }

  /// Settings → Clear Cache. Keeps preferences, the signed-in user's profile
  /// ([keepUserId]) and changes waiting to upload, which exist nowhere else.
  Future<void> clearCache({String? keepUserId}) async {
    await usersBox.deleteAll(
      usersBox.keys.where((key) => key != keepUserId).toList(),
    );
    await teamsBox.clear();
    await tasksBox.clear();
    await settingsBox.deleteAll(
      settingsBox.keys
          .where(
            (key) =>
                !_preferenceKeys.contains(key) &&
                !'$key'.startsWith(firstLoginKeyPrefix),
          )
          .toList(),
    );
  }
}
