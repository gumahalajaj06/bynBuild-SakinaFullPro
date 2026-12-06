import '../models/quran_models.dart';
import 'api_client.dart';

/// Quran text from AlQuran Cloud API (edition: quran-uthmani).
/// Text is cached locally after the first successful download.
class QuranService {
  static const _base = 'https://api.alquran.cloud/v1';
  static const attribution = 'النص القرآني: AlQuran Cloud API (quran-uthmani)';

  static Future<List<Surah>> surahs() async {
    final j = await ApiClient.getJson(
      Uri.parse('$_base/surah'),
      cacheKey: 'quran_surah_list',
      cacheFirst: true,
      validate: (m) =>
          m['code'] == 200 && m['data'] is List && (m['data'] as List).length == 114,
    );
    return (j['data'] as List)
        .map((e) => Surah.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<List<Ayah>> ayahs(Surah s) async {
    final j = await ApiClient.getJson(
      Uri.parse('$_base/surah/${s.number}/quran-uthmani'),
      cacheKey: 'quran_surah_${s.number}',
      cacheFirst: true,
      validate: (m) {
        final d = m['data'];
        if (m['code'] != 200 || d is! Map) return false;
        final a = d['ayahs'];
        return a is List && a.length == s.ayahCount;
      },
    );
    final list = (j['data'] as Map<String, dynamic>)['ayahs'] as List;
    return list.map((e) => Ayah.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Returns {text, ref} or null if unavailable.
  static Future<Map<String, String>?> ayahOfDay() async {
    final now = DateTime.now();
    final doy = now.difference(DateTime(now.year, 1, 1)).inDays;
    final n = ((doy * 37 + now.year) % 6236) + 1;
    try {
      final j = await ApiClient.getJson(
        Uri.parse('$_base/ayah/$n/quran-uthmani'),
        cacheKey: 'ayah_day_${now.year}_$doy',
        cacheFirst: true,
        retries: 1,
        validate: (m) => m['code'] == 200 && m['data'] is Map,
      );
      final d = j['data'] as Map<String, dynamic>;
      final s = d['surah'] as Map<String, dynamic>;
      return {
        'text': d['text'] as String,
        'ref': '${s['name']} • الآية ${d['numberInSurah']}',
      };
    } catch (_) {
      return null;
    }
  }
}
