import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeState {
  final ThemeMode themeMode;
  const ThemeState(this.themeMode);

  bool get isDark => themeMode == ThemeMode.dark;
}

class ThemeCubit extends Cubit<ThemeState> {
  static const _keyTheme = 'theme_mode';

  ThemeCubit() : super(const ThemeState(ThemeMode.light));

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_keyTheme) ?? false;
    emit(ThemeState(isDark ? ThemeMode.dark : ThemeMode.light));
  }

  Future<void> toggleTheme() async {
    final isDark = state.themeMode == ThemeMode.dark;
    final newMode = isDark ? ThemeMode.light : ThemeMode.dark;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTheme, !isDark);

    emit(ThemeState(newMode));
  }
}
