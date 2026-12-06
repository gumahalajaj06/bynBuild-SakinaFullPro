import 'package:flutter/material.dart';

import 'prefs.dart';

class AppSettings {
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  static void load() {
    final v = Prefs.p.getString('theme_mode');
    themeMode.value = switch (v) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static Future<void> setTheme(ThemeMode m) async {
    themeMode.value = m;
    final s = switch (m) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await Prefs.p.setString('theme_mode', s);
  }

  static String get city => Prefs.p.getString('prayer_city') ?? 'Makkah';
  static String get country =>
      Prefs.p.getString('prayer_country') ?? 'Saudi Arabia';
  static int get method => Prefs.p.getInt('prayer_method') ?? 4;

  static Future<void> setLocation(String city, String country, int method) async {
    await Prefs.p.setString('prayer_city', city);
    await Prefs.p.setString('prayer_country', country);
    await Prefs.p.setInt('prayer_method', method);
  }

  static bool get onboarded => Prefs.p.getBool('onboarded') ?? false;
  static Future<void> setOnboarded() => Prefs.p.setBool('onboarded', true);

  static double get quranFont => Prefs.p.getDouble('quran_font') ?? 26;
  static Future<void> setQuranFont(double v) =>
      Prefs.p.setDouble('quran_font', v);

  static Future<void> clearCaches() async {
    final keys = Prefs.p.getKeys().where((k) =>
        k.startsWith('quran_') ||
        k.startsWith('prayer_cache_') ||
        k.startsWith('ayah_day_'));
    for (final k in keys.toList()) {
      await Prefs.p.remove(k);
    }
  }
}
