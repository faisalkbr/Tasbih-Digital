import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan pengaturan sederhana secara lokal (getar & mode gelap).
class AppSettings {
  static bool getar = true;
  static bool darkMode = true;

  static const _kGetar = 'setting_getar';
  static const _kDark = 'setting_dark';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    getar = prefs.getBool(_kGetar) ?? true;
    darkMode = prefs.getBool(_kDark) ?? true;
  }

  static Future<void> setGetar(bool value) async {
    getar = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kGetar, value);
  }

  static Future<void> setDark(bool value) async {
    darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDark, value);
  }
}
