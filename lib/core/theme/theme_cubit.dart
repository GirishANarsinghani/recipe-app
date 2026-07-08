import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe/core/storage/hive_service.dart';

/// Persists the user's preferred [ThemeMode] (system/light/dark) to Hive so
/// it survives app restarts, in addition to following the OS theme by default.
class ThemeCubit extends Cubit<ThemeMode> {
  final HiveService hiveService;

  ThemeCubit(this.hiveService) : super(_load(hiveService));

  static ThemeMode _load(HiveService hiveService) {
    switch (hiveService.getThemeMode()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// Cycles system -> light -> dark -> system.
  Future<void> cycleTheme() async {
    final next = switch (state) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    await hiveService.saveThemeMode(next.name);
    emit(next);
  }
}
