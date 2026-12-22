import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../utils/logger.dart';
import 'hive_service.dart';

/// Applies the stored analytics and crash reporting choices to Firebase. Both
/// are on unless turned off.
class AnalyticsService {
  AnalyticsService({required HiveService hive}) : _hive = hive;

  final HiveService _hive;

  Future<void> initialize() async {
    try {
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(
        _hive.getSetting<bool>(HiveService.analyticsEnabledKey) ?? true,
      );
      // Crashlytics has no web implementation.
      if (!kIsWeb) {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          _hive.getSetting<bool>(HiveService.crashReportingEnabledKey) ?? true,
        );
      }
    } catch (e) {
      Logger.error('Could not set up analytics', error: e);
    }
  }
}
