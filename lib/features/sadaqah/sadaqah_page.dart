import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/services/prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/geo_widgets.dart';

const _defaultParent = 'صدقة جارية عن والدي: محمد نصار العجاج رحمه الله';
const _defaultChild = 'دعاء لابني: عامر جمعه العجاج';

class SadaqahPage extends StatefulWidget {
  const SadaqahPage({super.key});
  @override
  State<SadaqahPage> createState() => _SadaqahPageState();
}

class _SadaqahPageState extends State<SadaqahPage> {
  String get _parent => Prefs.p.getString('sadaqah_parent') ?? _defaultParent;
  String get _child => Prefs.p.getString('sadaqah_child') ?? _defaultChild;
  List<String> get _custom => Prefs.p.getStringList('sadaqah_custom') ?? <String>[];

  Future<String?> _prompt(String title, String initial) async {
    final ctrl = TextEditingController(text: initial);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctrl, maxLines: 4, minLines: 1, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('حفظ')),
        ],
      ),
    );
    ctrl.dispose();
    return (v == null || v.isEmpty) ? null : v;
  }

  Widget _dedication(String text, String key) => SurfaceCard(
        child: Row(children: [
          Expanded(
            child: Text(text,
                style: GoogleFonts.amiri(fontSize: 21, height: 1.9),
                textAlign: TextAlign.center),
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded, size: 20),
            onPressed: () async {
              final v = await _prompt('تعديل النص', text);
              if (v != null) {
                await Prefs.p.setString(key, v);
                if (mounted) setState(() {});
              }
            },
          ),
        ]),
      );

  Widget _dua(String text, String source, {VoidCallback? onDelete}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: GoogleFonts.amiri(fontSize: 22, height: 1.9)),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(
                    child: Text(source,
                        style: GoogleFonts.cairo(fontSize: 12, color: AppColors.gold))),
                IconButton(
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('تم النسخ')));
                  },
                ),
                if (onDelete != null)
                  IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      onPressed: onDelete),
              ]),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final custom = _custom;
    return Scaffold(
      appBar: AppBar(title: const Text('صدقة جارية ودعاء')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.deepGreen,
        onPressed: () async {
          final v = await _prompt('إضافة دعاء', '');
          if (v != null) {
            await Prefs.p.setStringList('sadaqah_custom', [...custom, v]);
            if (mounted) setState(() {});
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('إضافة دعاء'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          _dedication(_parent, 'sadaqah_parent'),
          const SizedBox(height: 10),
          _dedication(_child, 'sadaqah_child'),
          const SizedBox(height: 18),
          Text('أدعية قرآنية',
              style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: AppColors.gold)),
          const SizedBox(height: 8),
          _dua('رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا', 'سورة الإسراء: 24'),
          _dua('رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ',
              'سورة إبراهيم: 41'),
          _dua(
              'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
              'سورة الفرقان: 74'),
          if (custom.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('أدعيتي',
                style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: AppColors.gold)),
            const SizedBox(height: 8),
            for (var i = 0; i < custom.length; i++)
              _dua(custom[i], 'دعاء مضاف', onDelete: () async {
                final l = [...custom]..removeAt(i);
                await Prefs.p.setStringList('sadaqah_custom', l);
                if (mounted) setState(() {});
              }),
          ],
          const SizedBox(height: 8),
          Text('يُنصح بمراجعة نصوص الآيات على المصحف. النصوص أعلاه قابلة للتعديل.',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
