
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

class AppThemeState extends ChangeNotifier {
  bool _isDarkModeEnabled = false;

  bool get isDarkModeEnabled => _isDarkModeEnabled;

  void setLightTheme() {
    _isDarkModeEnabled = false;
    notifyListeners();
  }

  void setDarkTheme() {
    _isDarkModeEnabled = true;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkModeEnabled = !_isDarkModeEnabled;
    notifyListeners();
  }

  void setTheme(bool isDark) {
    _isDarkModeEnabled = isDark;
    notifyListeners();
  }
}

final appThemeStateNotifier = ChangeNotifierProvider((ref) => AppThemeState());
final themeModeProvider = Provider<ThemeMode>((ref) {
  final appThemeState = ref.watch(appThemeStateNotifier);
  return appThemeState.isDarkModeEnabled ? ThemeMode.dark : ThemeMode.light;
});