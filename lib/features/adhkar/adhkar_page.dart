import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/models/dhikr.dart';
import '../../core/services/prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic.dart';
import '../../core/widgets/geo_widgets.dart';

class AdhkarPage extends StatefulWidget {
  const AdhkarPage({super.key});
  @override
  State<AdhkarPage> createState() => _AdhkarPageState();
}

class _AdhkarPageState extends State<AdhkarPage> {
  String _cat = adhkarCategories.keys.first;
  late String _today = dayKey(DateTime.now());

  String _key(Dhikr d) => 'adhkar_${_today}_${d.id}';
  int _done(Dhikr d) => Prefs.p.getInt(_key(d)) ?? 0;

  Future<void> _tap(Dhikr d) async {
    final cur = _done(d);
    if (cur >= d.count) return;
    await Prefs.p.setInt(_key(d), cur + 1);
    HapticFeedback.selectionClick();
    if (cur + 1 == d.count) HapticFeedback.mediumImpact();
    if (mounted) setState(() {});
  }

  Future<void> _reset(Dhikr d) async {
    await Prefs.p.remove(_key(d));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final items = adhkarData.where((d) => d.category == _cat).toList();
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text('الأذكار',
                style: GoogleFonts.amiri(fontSize: 28, fontWeight: FontWeight.w700)),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: adhkarCategories.entries
                  .map((e) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(e.value),
                          selected: _cat == e.key,
                          selectedColor: AppColors.gold.withOpacity(0.35),
                          onSelected: (_) => setState(() => _cat = e.key),
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length + 1,
              itemBuilder: (context, i) {
                if (i == items.length) {
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                        'مجموعة مختارة من الأذكار مع ذكر مصدر كل ذكر. للتوسع راجع كتب الأذكار المعتمدة وأهل العلم.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall),
                  );
                }
                final d = items[i];
                final done = _done(d);
                final complete = done >= d.count;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SurfaceCard(
                    onTap: () => _tap(d),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.text,
                            style: GoogleFonts.amiri(fontSize: 22, height: 1.9)),
                        if (d.note != null) ...[
                          const SizedBox(height: 4),
                          Text(d.note!, style: Theme.of(context).textTheme.bodySmall),
                        ],
                        const SizedBox(height: 8),
                        Text('المصدر: ${d.source}',
                            style: GoogleFonts.cairo(
                                fontSize: 12, color: AppColors.gold)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: done / d.count),
                                  duration: const Duration(milliseconds: 300),
                                  builder: (_, v, __) => LinearProgressIndicator(
                                    value: v,
                                    minHeight: 8,
                                    color: AppColors.gold,
                                    backgroundColor: AppColors.gold.withOpacity(0.15),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            if (complete)
                              const Icon(Icons.check_circle_rounded,
                                  color: AppColors.gold)
                            else
                              Text('${toArabicDigits(done)} / ${toArabicDigits(d.count)}',
                                  style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
                            IconButton(
                                onPressed: () => _reset(d),
                                icon: const Icon(Icons.restart_alt_rounded, size: 20)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
