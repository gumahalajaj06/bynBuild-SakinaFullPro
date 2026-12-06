import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/models/quran_models.dart';
import '../../core/services/api_client.dart';
import '../../core/services/app_settings.dart';
import '../../core/services/prefs.dart';
import '../../core/services/quran_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic.dart';
import '../../core/widgets/geo_widgets.dart';

class SurahReaderPage extends StatefulWidget {
  final Surah surah;
  final int? initialAyah;
  const SurahReaderPage({super.key, required this.surah, this.initialAyah});
  @override
  State<SurahReaderPage> createState() => _SurahReaderPageState();
}

class _SurahReaderPageState extends State<SurahReaderPage> {
  late Future<List<Ayah>> _future = QuranService.ayahs(widget.surah);
  double _font = AppSettings.quranFont;
  int? _savedAyah;
  final Map<int, GlobalKey> _keys = {};
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    final raw = Prefs.p.getString('last_read');
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        if (m['surah'] == widget.surah.number) _savedAyah = m['ayah'] as int?;
      } catch (_) {}
    }
  }

  void _setFont(double v) {
    setState(() => _font = v.clamp(18.0, 44.0).toDouble());
    AppSettings.setQuranFont(_font);
  }

  Future<void> _saveMark(int ayah) async {
    await Prefs.p.setString(
        'last_read',
        jsonEncode({
          'surah': widget.surah.number,
          'ayah': ayah,
          'name': widget.surah.name,
        }));
    if (mounted) setState(() => _savedAyah = ayah);
  }

  void _ayahSheet(Ayah a) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.bookmark_add_rounded),
              title: const Text('حفظ موضع القراءة هنا'),
              onTap: () {
                Navigator.pop(ctx);
                _saveMark(a.numberInSurah);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم حفظ موضع القراءة')));
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: const Text('نسخ الآية'),
              onTap: () {
                Navigator.pop(ctx);
                Clipboard.setData(ClipboardData(
                    text:
                        '${a.text} ﴿${toArabicDigits(a.numberInSurah)}﴾ — ${widget.surah.name}'));
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('تم النسخ')));
              },
            ),
          ],
        ),
      ),
    );
  }

  void _scrollToInitial() {
    if (_scrolled || widget.initialAyah == null) return;
    _scrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _keys[widget.initialAyah]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx,
            duration: const Duration(milliseconds: 500), alignment: 0.1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.surah;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.name, style: GoogleFonts.amiri(fontSize: 26, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
              onPressed: () => _setFont(_font - 2),
              icon: const Icon(Icons.text_decrease_rounded)),
          IconButton(
              onPressed: () => _setFont(_font + 2),
              icon: const Icon(Icons.text_increase_rounded)),
        ],
      ),
      body: FutureBuilder<List<Ayah>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            final e = snap.error;
            return errorBox(e is DataUnavailable ? e.message : 'حدث خطأ غير متوقع.',
                () => setState(() => _future = QuranService.ayahs(s)));
          }
          final ayahs = snap.data!;
          for (final a in ayahs) {
            _keys.putIfAbsent(a.numberInSurah, () => GlobalKey());
          }
          _scrollToInitial();
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              children: [
                Text(
                    '${s.typeAr} • ${toArabicDigits(s.ayahCount)} آية',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                for (final a in ayahs)
                  InkWell(
                    key: _keys[a.numberInSurah],
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _ayahSheet(a),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: _savedAyah == a.numberInSurah
                            ? AppColors.gold.withOpacity(0.16)
                            : null,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text.rich(
                        TextSpan(children: [
                          TextSpan(text: '${a.text} '),
                          TextSpan(
                            text: '﴿${toArabicDigits(a.numberInSurah)}﴾',
                            style: TextStyle(
                                color: AppColors.gold, fontSize: _font * 0.8),
                          ),
                        ]),
                        textAlign: TextAlign.justify,
                        style: GoogleFonts.amiriQuran(fontSize: _font, height: 2.1),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(QuranService.attribution,
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          );
        },
      ),
    );
  }
}
