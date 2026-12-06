String toArabicDigits(Object n) {
  const western = '0123456789';
  const eastern = '٠١٢٣٤٥٦٧٨٩';
  final b = StringBuffer();
  for (final ch in n.toString().split('')) {
    final i = western.indexOf(ch);
    b.write(i >= 0 ? eastern[i] : ch);
  }
  return b.toString();
}

String two(int n) => n.toString().padLeft(2, '0');

String formatTime12(String hhmm) {
  final parts = hhmm.split(':');
  var h = int.tryParse(parts[0]) ?? 0;
  final m = parts.length > 1 ? parts[1] : '00';
  final suffix = h >= 12 ? 'م' : 'ص';
  h = h % 12;
  if (h == 0) h = 12;
  return '${toArabicDigits(h)}:${toArabicDigits(m)} $suffix';
}

String formatCountdown(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  return toArabicDigits('${two(s ~/ 3600)}:${two((s % 3600) ~/ 60)}:${two(s % 60)}');
}

String dayKey(DateTime d) => '${d.year}${two(d.month)}${two(d.day)}';

const gregorianMonthsAr = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];
const weekdaysAr = [
  'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
];

String gregorianLabel(DateTime d) =>
    '${weekdaysAr[d.weekday - 1]}، ${toArabicDigits(d.day)} ${gregorianMonthsAr[d.month - 1]} ${toArabicDigits(d.year)}';
