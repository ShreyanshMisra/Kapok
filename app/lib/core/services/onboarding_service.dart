import 'hive_service.dart';

/// Remembers which introductions have been shown on this device.
class OnboardingService {
  OnboardingService({required HiveService hive}) : _hive = hive;

  final HiveService _hive;

  /// Whether the intro slides were finished or skipped.
  bool get hasSeenIntro =>
      _hive.getSetting<bool>(HiveService.onboardingCompletedKey) ?? false;

  Future<void> markIntroSeen() =>
      _hive.storeSetting(HiveService.onboardingCompletedKey, true);

  /// Whether this account has signed in on this device before. The first time,
  /// the app opens on the About page.
  bool hasSignedInBefore(String userId) =>
      _hive.getSetting<bool>(_signInKey(userId)) ?? false;

  Future<void> markSignedIn(String userId) =>
      _hive.storeSetting(_signInKey(userId), true);

  static String _signInKey(String userId) =>
      '${HiveService.firstLoginKeyPrefix}$userId';
}
