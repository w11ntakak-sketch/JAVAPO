import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  // ТОЛЬКО тёмная тема, без переключения
  ThemeMode _themeMode = ThemeMode.dark;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => true; // Всегда тёмная

  // Методы оставляем для совместимости, но они ничего не делают
  void toggleTheme() {
    // Ничего не делаем - тема всегда тёмная
  }

  void setDark() {
    // Уже тёмная
  }

  void setLight() {
    // Не переключаем на светлую
  }
}