import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _playbackSpeedKey = 'playback_speed';

  // Get saved playback speed, default to 1.0
  static Future<double> getPlaybackSpeed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_playbackSpeedKey) ?? 1.0;
  }

  // Save playback speed
  static Future<void> setPlaybackSpeed(double speed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_playbackSpeedKey, speed);
  }
}

