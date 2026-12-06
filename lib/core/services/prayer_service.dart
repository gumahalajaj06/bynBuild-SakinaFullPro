import '../utils/arabic.dart';
import 'api_client.dart';

class PrayerDay {
  final Map<String, String> times;
  final String? hijri;
  final bool stale;
  final String gregorianDate;
  const PrayerDay(this.times, this.hijri, this.stale, this.gregorianDate);
}

class NextPrayer {
  final String key;
  final DateTime time;
  const NextPrayer(this.key, this.time);
}

/// Prayer times from Aladhan API (network first, cached fallback).
class PrayerService {
  static const attribution = 'مواقيت الصلاة: Aladhan API';
  static const order = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
  static const prayersOnly = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
  static const namesAr = {
    'Fajr': 'الفجر',
    'Sunrise': 'الشروق',
    'Dhuhr': 'الظهر',
    'Asr': 'العصر',
    'Maghrib': 'المغرب',
    'Isha': 'العشاء',
  };
  static const methods = {
    4: 'أم القرى (مكة)',
    5: 'الهيئة المصرية',
    3: 'رابطة العالم الإسلامي',
    2: 'أمريكا الشمالية (ISNA)',
    1: 'جامعة العلوم - كراتشي',
  };

  static Future<PrayerDay> fetch(String city, String country, int method) async {
    final j = await ApiClient.getJson(
      Uri.https('api.aladhan.com', '/v1/timingsByCity', {
        'city': city,
        'country': country,
        'method': '$method',
      }),
      cacheKey: 'prayer_cache_${city}_${country}_$method',
      validate: (m) {
        final d = m['data'];
        if (m['code'] != 200 || d is! Map) return false;
        final t = d['timings'];
        return t is Map && prayersOnly.every((k) => t[k] is String);
      },
    );
    return _parse(j);
  }

  static PrayerDay _parse(JsonMap j) {
    final d = j['data'] as Map<String, dynamic>;
    final t = d['timings'] as Map<String, dynamic>;
    final times = <String, String>{};
    for (final k in order) {
      final v = t[k];
      if (v is String && v.length >= 5) times[k] = v.substring(0, 5);
    }
    String? hijri;
    String gDate = '';
    try {
      final date = d['date'] as Map<String, dynamic>;
      final h = date['hijri'] as Map<String, dynamic>;
      final hm = h['month'] as Map<String, dynamic>;
      hijri = '${toArabicDigits(h['day'])} ${hm['ar']} ${toArabicDigits(h['year'])} هـ';
      gDate = ((date['gregorian'] as Map<String, dynamic>)['date'] ?? '') as String;
    } catch (_) {}
    final now = DateTime.now();
    final today = '${two(now.day)}-${two(now.month)}-${now.year}';
    return PrayerDay(times, hijri, gDate.isNotEmpty && gDate != today, gDate);
  }

  static NextPrayer? next(PrayerDay d, DateTime now) {
    DateTime at(String key, int addDays) {
      final p = d.times[key]!.split(':');
      return DateTime(now.year, now.month, now.day + addDays,
          int.parse(p[0]), int.parse(p[1]));
    }

    for (final k in prayersOnly) {
      if (!d.times.containsKey(k)) continue;
      final t = at(k, 0);
      if (t.isAfter(now)) return NextPrayer(k, t);
    }
    if (d.times.containsKey('Fajr')) return NextPrayer('Fajr', at('Fajr', 1));
    return null;
  }
}
