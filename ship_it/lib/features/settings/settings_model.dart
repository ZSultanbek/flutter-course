import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferences that survive a restart: dark mode, and in debug builds a
/// developer override for the API host.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs);

  static const devHostKey = 'dev_api_host';

  final SharedPreferencesAsync _prefs;

  bool dark = false;

  /// Null means "use Env.host". Only ever read in debug builds.
  String? devHost;

  Future<void> load() async {
    dark = await _prefs.getBool('dark') ?? false;
    if (kDebugMode) devHost = await _prefs.getString(devHostKey);
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await _prefs.setBool('dark', value);
  }

  /// Takes effect on the next start: main.dart builds the ApiClient once.
  Future<void> setDevHost(String? host) async {
    devHost = (host == null || host.trim().isEmpty) ? null : host.trim();
    notifyListeners();
    if (devHost == null) {
      await _prefs.remove(devHostKey);
    } else {
      await _prefs.setString(devHostKey, devHost!);
    }
  }
}
