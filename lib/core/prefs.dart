import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  static const String keySound = "ludo_sound_enabled";
  static const String keyVibration = "ludo_vibration_enabled";

  static bool _soundEnabled = true;
  static bool _vibrationEnabled = true;

  static bool get soundEnabled => _soundEnabled;
  static bool get vibrationEnabled => _vibrationEnabled;

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _soundEnabled = prefs.getBool(keySound) ?? true;
      _vibrationEnabled = prefs.getBool(keyVibration) ?? true;
    } catch (_) {
      _soundEnabled = true;
      _vibrationEnabled = true;
    }
  }

  static Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(keySound, enabled);
    } catch (_) {}
  }

  static Future<void> setVibrationEnabled(bool enabled) async {
    _vibrationEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(keyVibration, enabled);
    } catch (_) {}
  }
}
