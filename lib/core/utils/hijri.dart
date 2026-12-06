import 'arabic.dart';

/// Tabular (arithmetic) Islamic calendar. May differ by ±1 day from the
/// Umm al-Qura calendar; the app prefers the date returned by Aladhan API.
class HijriDate {
  final int year;
  final int month;
  final int day;
  const HijriDate(this.year, this.month, this.day);

  static const monthNames = [
    'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة',
    'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
  ];

  factory HijriDate.fromGregorian(DateTime d) {
    final a = (14 - d.month) ~/ 12;
    final y0 = d.year + 4800 - a;
    final m0 = d.month + 12 * a - 3;
    final jd = d.day +
        (153 * m0 + 2) ~/ 5 +
        365 * y0 +
        y0 ~/ 4 -
        y0 ~/ 100 +
        y0 ~/ 400 -
        32045;
    var l = jd - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    var m = (24 * l) ~/ 709;
    final day = l - (709 * m) ~/ 24;
    final year = 30 * n + j - 30;
    if (m < 1) m = 1;
    if (m > 12) m = 12;
    return HijriDate(year, m, day);
  }

  String format() =>
      '${toArabicDigits(day)} ${monthNames[month - 1]} ${toArabicDigits(year)} هـ';
}
