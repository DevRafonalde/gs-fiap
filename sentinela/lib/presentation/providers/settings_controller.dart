import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferencias de aparencia e acessibilidade, persistidas.
class SettingsController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _colorBlind = false;
  double _textScale = 1.0;

  ThemeMode get themeMode => _themeMode;
  bool get colorBlind => _colorBlind;
  double get textScale => _textScale;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final tm = p.getString('sentinela_theme');
    _themeMode = tm == 'light'
        ? ThemeMode.light
        : tm == 'dark'
            ? ThemeMode.dark
            : ThemeMode.system;
    _colorBlind = p.getBool('sentinela_colorblind') ?? false;
    _textScale = p.getDouble('sentinela_textscale') ?? 1.0;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString('sentinela_theme',
        mode == ThemeMode.light ? 'light' : mode == ThemeMode.dark ? 'dark' : 'system');
  }

  Future<void> setColorBlind(bool v) async {
    _colorBlind = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool('sentinela_colorblind', v);
  }

  Future<void> setTextScale(double v) async {
    _textScale = v.clamp(0.85, 1.4);
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setDouble('sentinela_textscale', _textScale);
  }
}
