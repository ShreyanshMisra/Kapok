import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../localization/app_localizations.dart';
import '../services/hive_service.dart';

/// The chosen app language, saved across launches. English by default.
class LanguageCubit extends Cubit<Locale> {
  LanguageCubit({required HiveService hive})
    : _hive = hive,
      super(
        AppLocalizations.supportedLocales.firstWhere(
          (l) => l.languageCode == hive.getSetting<String>(_key),
          orElse: () => const Locale('en'),
        ),
      );

  static const _key = HiveService.languageKey;

  final HiveService _hive;

  Future<void> setLanguage(Locale locale) async {
    emit(locale);
    await _hive.storeSetting(_key, locale.languageCode);
  }
}
