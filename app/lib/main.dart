import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/kapok_app.dart';
import 'app/startup_error_app.dart';
import 'core/constants/mapbox_constants.dart';
import 'core/utils/logger.dart';
import 'firebase_options.dart';
import 'injection_container.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await _start();
  }, _reportUncaughtError);
}

Future<void> _start() async {
  try {
    await dotenv.load(fileName: '.env');
    MapboxConstants.validateConfiguration();

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    _setUpCrashReporting();

    // A retry after a failed start registers everything again.
    await sl.reset();
    initializeDependencies();
    await initializeCoreServices();
    runApp(const KapokApp());
  } catch (error, stack) {
    _reportUncaughtError(error, stack);
    runApp(StartupErrorApp(onRetry: _start));
  }
}

void _setUpCrashReporting() {
  // Crashlytics has no web implementation, so keep Flutter's handlers there.
  if (kIsWeb) return;
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
}

void _reportUncaughtError(Object error, StackTrace stack) {
  Logger.error('Uncaught error', error: error, stackTrace: stack);
  // Startup can fail before Firebase is ready.
  if (kIsWeb || Firebase.apps.isEmpty) return;
  FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
}
