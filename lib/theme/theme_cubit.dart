import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'themes.dart'; // <-- import your custom theme file

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(ThemeState(lightTheme)); // use imported custom theme

  void toggleTheme(bool isDark) {
    final themeData = isDark ? darkTheme : lightTheme;
    emit(ThemeState(themeData));
    saveTheme(isDark);
  }

  Future<void> saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', isDark);
  }

  static Future<bool> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isDark') ?? false;
  }

  Future<void> setsInitialTheme() async {
    final isDark = await loadTheme();
    final themeData = isDark ? darkTheme : lightTheme;
    emit(ThemeState(themeData));
  }
}
