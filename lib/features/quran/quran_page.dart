import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/models/quran_models.dart';
import '../../core/services/api_client.dart';
import '../../core/services/quran_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic.dart';
import '../../core/widgets/geo_widgets.dart';
import 'surah_reader_page.dart';

class QuranPage extends StatefulWidget {
  const QuranPage({super.key});
  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  late Future<List<Surah>> _future = QuranService.surahs();
  String _q = '';

  void _retry() => setState(() => _future = QuranService.surahs());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                Text('القرآن الكريم',
                    style: GoogleFonts.amiri(
                        fontSize: 28, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                TextField(
                  onChanged: (v) => setState(() => _q = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم السورة أو رقمها',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: AppColors.gold.withOpacity(0.10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Surah>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  final e = snap.error;
                  return errorBox(
                      e is DataUnavailable ? e.message : 'حدث خطأ غير متوقع.',
                      _retry);
                }
                final all = snap.data ?? const <Surah>[];
                final list = _q.isEmpty
                    ? all
                    : all.where((s) {
                        final q = _q.toLowerCase();
                        return s.name.contains(_q) ||
                            s.englishName.toLowerCase().contains(q) ||
                            s.number.toString() == _q;
                      }).toList();
                if (list.isEmpty) {
                  return const Center(child: Text('لا توجد نتائج'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: list.length + 1,
                  itemBuilder: (context, i) {
                    if (i == list.length) {
                      return Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(QuranService.attribution,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall),
                      );
                    }
                    final s = list[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SurfaceCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        onTap: () => Navigator.of(context)
                            .push(fadeRoute<void>(SurahReaderPage(surah: s))),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.gold, width: 1.2),
                              ),
                              child: Text(toArabicDigits(s.number),
                                  style: GoogleFonts.cairo(
                                      fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.name,
                                      style: GoogleFonts.amiri(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700)),
                                  Text(
                                      '${s.typeAr} • ${toArabicDigits(s.ayahCount)} آية',
                                      style: Theme.of(context).textTheme.bodySmall),
                                ],
                              ),
                            ),
                            Text(s.englishName,
                                style: GoogleFonts.cairo(
                                    fontSize: 13, color: AppColors.gold)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
