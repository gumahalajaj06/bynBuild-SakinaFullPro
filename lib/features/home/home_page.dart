import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/models/dhikr.dart';
import '../../core/services/api_client.dart';
import '../../core/services/app_settings.dart';
import '../../core/services/prayer_service.dart';
import '../../core/services/prefs.dart';
import '../../core/services/quran_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic.dart';
import '../../core/utils/hijri.dart';
import '../../core/widgets/geo_widgets.dart';
import '../quran/surah_reader_page.dart';
import '../sadaqah/sadaqah_page.dart';
import '../settings/settings_page.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  const HomePage({super.key, required this.onNavigate});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  PrayerDay? _day;
  String? _error;
  bool _loading = true;
  DateTime _now = DateTime.now();
  Timer? _timer;
  Map<String, String>? _ayah;
  bool _ayahLoaded = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    _load();
    QuranService.ayahOfDay().then((a) {
      if (mounted) setState(() {
        _ayah = a;
        _ayahLoaded = true;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await PrayerService.fetch(
          AppSettings.city, AppSettings.country, AppSettings.method);
      if (mounted) setState(() => _day = d);
    } on DataUnavailable catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'حدث خطأ غير متوقع.');
    }
    if (mounted) setState(() => _loading = false);
  }

  String get _greeting {
    final h = _now.hour;
    if (h < 12) return 'صباح الخير';
    if (h < 17) return 'نهارك سعيد';
    return 'مساء الخير';
  }

  Future<void> _openLastRead() async {
    final raw = Prefs.p.getString('last_read');
    if (raw == null) {
      widget.onNavigate(1);
      return;
    }
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      final list = await QuranService.surahs();
      final s = list.firstWhere((e) => e.number == m['surah']);
      if (!mounted) return;
      await Navigator.of(context).push(fadeRoute<void>(
          SurahReaderPage(surah: s, initialAyah: m['ayah'] as int?)));
      if (mounted) setState(() {});
    } catch (_) {
      widget.onNavigate(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final dhikr = adhkarData[
        DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays %
            adhkarData.length];
    final hijri = _day?.hijri ?? HijriDate.fromGregorian(_now).format();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _header(hijri),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _prayerRow(dark),
                const SizedBox(height: 18),
                _shortcuts(),
                const SizedBox(height: 18),
                _lastReadCard(),
                const SizedBox(height: 14),
                _ayahCard(),
                const SizedBox(height: 14),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ذكر اليوم',
                          style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w700, color: AppColors.gold)),
                      const SizedBox(height: 8),
                      Text(dhikr.text,
                          style: GoogleFonts.amiri(fontSize: 22, height: 1.9)),
                      const SizedBox(height: 6),
                      Text(dhikr.source,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(String hijri) {
    final next = _day == null ? null : PrayerService.next(_day!, _now);
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 16, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.emerald, AppColors.deepGreen],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('السلام عليكم ورحمة الله',
                        style: GoogleFonts.amiri(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppColors.softGold)),
                    Text(_greeting,
                        style: GoogleFonts.cairo(color: Colors.white70)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () async {
                  await Navigator.of(context)
                      .push(fadeRoute<void>(const SettingsPage()));
                  _load();
                },
                icon: const Icon(Icons.settings_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(hijri, style: GoogleFonts.cairo(color: Colors.white, fontSize: 15)),
          Text(gregorianLabel(_now),
              style: GoogleFonts.cairo(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 18),
          GlassCard(
            child: _loading && _day == null
                ? const Center(
                    child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(color: AppColors.gold)))
                : (next == null
                    ? Column(children: [
                        Text(_error ?? 'لا تتوفر مواقيت حالياً',
                            style: const TextStyle(color: Colors.white),
                            textAlign: TextAlign.center),
                        TextButton(
                            onPressed: _load, child: const Text('إعادة المحاولة'))
                      ])
                    : Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    'الصلاة القادمة: ${PrayerService.namesAr[next.key]}',
                                    style: GoogleFonts.cairo(
                                        color: Colors.white70)),
                                Text(formatCountdown(next.time.difference(_now)),
                                    style: GoogleFonts.cairo(
                                        fontSize: 34,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(formatTime12(_day!.times[next.key]!),
                                  style: GoogleFonts.cairo(
                                      fontSize: 18, color: AppColors.softGold)),
                              Row(children: [
                                const Icon(Icons.place_rounded,
                                    size: 14, color: Colors.white60),
                                Text(AppSettings.city,
                                    style: GoogleFonts.cairo(
                                        fontSize: 12, color: Colors.white60)),
                              ]),
                            ],
                          ),
                        ],
                      )),
          ),
          if (_day != null && _day!.stale)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'تنبيه: المواقيت محفوظة من تاريخ سابق (${toArabicDigits(_day!.gregorianDate)}). اتصل بالإنترنت للتحديث.',
                style: GoogleFonts.cairo(fontSize: 12, color: AppColors.softGold),
              ),
            ),
        ],
      ),
    );
  }

  Widget _prayerRow(bool dark) {
    final d = _day;
    if (d == null) return const SizedBox.shrink();
    final next = PrayerService.next(d, _now);
    return SizedBox(
      height: 84,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: PrayerService.order.where(d.times.containsKey).map((k) {
          final active = next?.key == k;
          return Container(
            width: 78,
            margin: const EdgeInsetsDirectional.only(end: 10),
            decoration: BoxDecoration(
              color: active
                  ? AppColors.gold
                  : (dark ? AppColors.nightCard : Colors.white),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.gold.withOpacity(0.4), width: 0.8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(PrayerService.namesAr[k]!,
                    style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w700,
                        color: active ? AppColors.deepGreen : null)),
                const SizedBox(height: 2),
                Text(formatTime12(d.times[k]!),
                    style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: active ? AppColors.deepGreen : null)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _shortcuts() {
    Widget tile(IconData icon, String label, VoidCallback onTap) => Expanded(
          child: SurfaceCard(
            onTap: onTap,
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(children: [
              Icon(icon, color: AppColors.gold, size: 28),
              const SizedBox(height: 6),
              Text(label,
                  style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        );
    return Row(children: [
      tile(Icons.menu_book_rounded, 'القرآن', () => widget.onNavigate(1)),
      const SizedBox(width: 10),
      tile(Icons.auto_awesome, 'الأذكار', () => widget.onNavigate(2)),
      const SizedBox(width: 10),
      tile(Icons.blur_circular, 'المسبحة', () => widget.onNavigate(3)),
      const SizedBox(width: 10),
      tile(Icons.volunteer_activism_rounded, 'صدقة جارية', () {
        Navigator.of(context).push(fadeRoute<void>(const SadaqahPage()));
      }),
    ]);
  }

  Widget _lastReadCard() {
    String subtitle = 'ابدأ قراءة القرآن الكريم';
    final raw = Prefs.p.getString('last_read');
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        subtitle = 'تابع القراءة: ${m['name']} • الآية ${toArabicDigits(m['ayah'])}';
      } catch (_) {}
    }
    return SurfaceCard(
      onTap: _openLastRead,
      child: Row(children: [
        const Icon(Icons.bookmark_rounded, color: AppColors.gold, size: 32),
        const SizedBox(width: 12),
        Expanded(
            child: Text(subtitle,
                style: GoogleFonts.cairo(fontWeight: FontWeight.w600))),
        const Icon(Icons.chevron_left_rounded),
      ]),
    );
  }

  Widget _ayahCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('آية اليوم',
              style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w700, color: AppColors.gold)),
          const SizedBox(height: 8),
          if (_ayah != null) ...[
            Text(_ayah!['text']!,
                style: GoogleFonts.amiriQuran(fontSize: 24, height: 2)),
            const SizedBox(height: 6),
            Text(_ayah!['ref']!, style: Theme.of(context).textTheme.bodySmall),
          ] else
            Text(
                _ayahLoaded
                    ? 'تعذّر تحميل الآية. تحتاج أول مرة إلى اتصال بالإنترنت.'
                    : 'جارٍ التحميل…',
                style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
