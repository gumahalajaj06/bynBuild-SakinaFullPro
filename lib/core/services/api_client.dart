import 'dart:convert';

import 'package:http/http.dart' as http;

import 'prefs.dart';

class DataUnavailable implements Exception {
  final String message;
  const DataUnavailable(this.message);
  @override
  String toString() => message;
}

typedef JsonMap = Map<String, dynamic>;

/// HTTP + timeout + retry + validation + offline cache (SharedPreferences).
class ApiClient {
  static JsonMap? _decode(String s) {
    try {
      final d = jsonDecode(s);
      if (d is Map<String, dynamic>) return d;
    } catch (_) {}
    return null;
  }

  static Future<JsonMap> getJson(
    Uri uri, {
    required String cacheKey,
    bool cacheFirst = false,
    bool Function(JsonMap)? validate,
    int retries = 2,
  }) async {
    bool ok(JsonMap m) => validate == null || validate(m);

    JsonMap? fromCache() {
      final c = Prefs.p.getString(cacheKey);
      if (c == null) return null;
      final m = _decode(c);
      return (m != null && ok(m)) ? m : null;
    }

    if (cacheFirst) {
      final c = fromCache();
      if (c != null) return c;
    }

    for (var i = 0; i <= retries; i++) {
      try {
        final res = await http.get(uri).timeout(const Duration(seconds: 15));
        if (res.statusCode == 200) {
          final body = utf8.decode(res.bodyBytes);
          final m = _decode(body);
          if (m != null && ok(m)) {
            await Prefs.p.setString(cacheKey, body);
            return m;
          }
        }
      } catch (_) {}
      await Future<void>.delayed(Duration(milliseconds: 400 * (i + 1)));
    }

    final c = fromCache();
    if (c != null) return c;
    throw const DataUnavailable(
        'تعذّر تحميل البيانات. تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى.');
  }
}
