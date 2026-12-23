import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keyLastCategory = 'last_category';

  Future<void> setDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, isDark);
  }

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<void> setLastCategory(String category) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastCategory, category);
  }

  Future<String> getLastCategory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastCategory) ?? 'Chicken';
  }
}