import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferences that survive a restart: dark mode.
class SettingsModel extends ChangeNotifier {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  bool dark = false;

  Future<void> load() async {
    dark = await _prefs.getBool('dark') ?? false;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await _prefs.setBool('dark', value);
  }
}
