import 'package:shared_preferences/shared_preferences.dart';

class Prefs {
  static SharedPreferences? _instance;

  static Future<void> init() async {
    _instance = await SharedPreferences.getInstance();
  }

  static SharedPreferences get p {
    final i = _instance;
    if (i == null) {
      throw StateError('Prefs.init() must be awaited before use');
    }
    return i;
  }
}
