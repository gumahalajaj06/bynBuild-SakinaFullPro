import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/core/models/dhikr.dart';
import 'package:sakinah/core/utils/arabic.dart';
import 'package:sakinah/core/utils/hijri.dart';

void main() {
  test('Arabic digits conversion', () {
    expect(toArabicDigits(123), '١٢٣');
    expect(toArabicDigits('5:07'), '٥:٠٧');
  });

  test('Time and countdown formatting', () {
    expect(formatCountdown(const Duration(hours: 1, minutes: 2, seconds: 3)),
        toArabicDigits('01:02:03'));
    expect(formatTime12('13:05'), '${toArabicDigits(1)}:${toArabicDigits('05')} م');
  });

  test('Hijri conversion yields valid ranges', () {
    for (var i = 0; i < 800; i += 7) {
      final h = HijriDate.fromGregorian(DateTime(2024, 1, 1).add(Duration(days: i)));
      expect(h.month, inInclusiveRange(1, 12));
      expect(h.day, inInclusiveRange(1, 30));
      expect(h.year, inInclusiveRange(1445, 1448));
    }
  });

  test('Every dhikr has a source and positive count', () {
    final ids = <String>{};
    for (final d in adhkarData) {
      expect(d.source.isNotEmpty, true);
      expect(d.count, greaterThan(0));
      expect(adhkarCategories.containsKey(d.category), true);
      expect(ids.add(d.id), true);
    }
  });
}
