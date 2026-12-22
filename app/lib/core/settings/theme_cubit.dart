import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/hive_service.dart';

/// The chosen light/dark/system mode, saved across launches.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({required HiveService hive})
    : _hive = hive,
      super(
        ThemeMode.values.asNameMap()[hive.getSetting<String>(_key)] ??
            ThemeMode.system,
      );

  static const _key = HiveService.themeModeKey;

  final HiveService _hive;

  Future<void> setMode(ThemeMode mode) async {
    emit(mode);
    await _hive.storeSetting(_key, mode.name);
  }
}
