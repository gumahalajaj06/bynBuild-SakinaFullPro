import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/services/prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic.dart';

const _presets = [
  'سُبْحَانَ اللَّهِ',
  'الْحَمْدُ لِلَّهِ',
  'اللَّهُ أَكْبَرُ',
  'لَا إِلَهَ إِلَّا اللَّهُ',
  'أَسْتَغْفِرُ اللَّهَ',
  'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
];

class _BeadsPainter extends CustomPainter {
  final int lit;
  final double progress;
  final bool dark;
  _BeadsPainter(this.lit, this.progress, this.dark);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 16;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = AppColors.gold.withOpacity(0.18);
    canvas.drawCircle(c, r, track);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = AppColors.gold;
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2,
        2 * math.pi * progress, false, arc);
    const n = 33;
    for (var i = 0; i < n; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / n;
      final p = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      final on = i < lit;
      final base = on ? AppColors.gold : (dark ? const Color(0xFF1F5A4C) : const Color(0xFF8FBFB0));
      final light = on ? const Color(0xFFFFF1B8) : (dark ? const Color(0xFF3E8B77) : Colors.white);
      final rect = Rect.fromCircle(center: p, radius: 8);
      final paint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.4),
          colors: [light, base],
        ).createShader(rect);
      canvas.drawCircle(p, 8, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BeadsPainter o) =>
      o.lit != lit || o.progress != progress || o.dark != dark;
}

class TasbeehPage extends StatefulWidget {
  const TasbeehPage({super.key});
  @override
  State<TasbeehPage> createState() => _TasbeehPageState();
}

class _TasbeehPageState extends State<TasbeehPage> {
  int _count = Prefs.p.getInt('tasbeeh_count') ?? 0;
  int _target = Prefs.p.getInt('tasbeeh_target') ?? 33;
  int _dhikr = Prefs.p.getInt('tasbeeh_dhikr') ?? 0;
  int _rounds = Prefs.p.getInt('tasbeeh_rounds') ?? 0;
  bool _haptics = Prefs.p.getBool('tasbeeh_haptics') ?? true;
  bool _pressed = false;

  String get _totalKey => 'tasbeeh_total_${dayKey(DateTime.now())}';
  int get _today => Prefs.p.getInt(_totalKey) ?? 0;

  Future<void> _save() async {
    await Prefs.p.setInt('tasbeeh_count', _count);
    await Prefs.p.setInt('tasbeeh_target', _target);
    await Prefs.p.setInt('tasbeeh_dhikr', _dhikr);
    await Prefs.p.setInt('tasbeeh_rounds', _rounds);
  }

  void _tap() {
    setState(() {
      _count++;
      Prefs.p.setInt(_totalKey, _today + 1);
      if (_target > 0 && _count >= _target) {
        _count = 0;
        _rounds++;
        if (_haptics) HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('اكتمل العدد المستهدف، بارك الله فيك'),
                duration: Duration(seconds: 2)));
      } else if (_haptics) {
        HapticFeedback.selectionClick();
      }
    });
    _save();
  }

  void _undo() {
    if (_count == 0) return;
    setState(() {
      _count--;
      final t = _today;
      if (t > 0) Prefs.p.setInt(_totalKey, t - 1);
    });
    _save();
  }

  void _reset() {
    setState(() {
      _count = 0;
      _rounds = 0;
    });
    _save();
  }

  Future<void> _customTarget() async {
    final ctrl = TextEditingController();
    final v = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('عدد مستهدف مخصص'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(hintText: 'مثال: 500'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text)),
              child: const Text('حفظ')),
        ],
      ),
    );
    ctrl.dispose();
    if (v != null && v > 0 && v <= 100000) {
      setState(() {
        _target = v;
        _count = 0;
      });
      _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final progress = _target > 0 ? _count / _target : 0.0;
    final lit = _count == 0 ? 0 : (_count % 33 == 0 ? 33 : _count % 33);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('المسبحة',
                      style: GoogleFonts.amiri(
                          fontSize: 28, fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  tooltip: 'الاهتزاز',
                  onPressed: () {
                    setState(() => _haptics = !_haptics);
                    Prefs.p.setBool('tasbeeh_haptics', _haptics);
                  },
                  icon: Icon(_haptics ? Icons.vibration_rounded : Icons.phone_android_rounded),
                ),
              ],
            ),
            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _presets.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ChoiceChip(
                  label: Text(_presets[i], style: GoogleFonts.amiri(fontSize: 16)),
                  selected: _dhikr == i,
                  selectedColor: AppColors.gold.withOpacity(0.35),
                  onSelected: (_) {
                    setState(() {
                      _dhikr = i;
                      _count = 0;
                    });
                    _save();
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(_presets[_dhikr],
                textAlign: TextAlign.center,
                style: GoogleFonts.amiri(fontSize: 30, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            SizedBox(
              width: 320,
              height: 320,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(320, 320),
                    painter: _BeadsPainter(lit, progress.clamp(0.0, 1.0).toDouble(), dark),
                  ),
                  GestureDetector(
                    onTapDown: (_) => setState(() => _pressed = true),
                    onTapCancel: () => setState(() => _pressed = false),
                    onTapUp: (_) => setState(() => _pressed = false),
                    onTap: _tap,
                    child: AnimatedScale(
                      scale: _pressed ? 0.94 : 1,
                      duration: const Duration(milliseconds: 90),
                      child: Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            center: Alignment(-0.3, -0.4),
                            colors: [AppColors.emerald, AppColors.deepGreen],
                          ),
                          border: Border.all(color: AppColors.gold, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.gold.withOpacity(_pressed ? 0.15 : 0.35),
                              blurRadius: _pressed ? 10 : 26,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(toArabicDigits(_count),
                                style: GoogleFonts.cairo(
                                    fontSize: 64,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                            Text(
                                _target > 0
                                    ? 'من ${toArabicDigits(_target)}'
                                    : 'عدّ حر',
                                style: GoogleFonts.cairo(color: AppColors.softGold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
                'الدورات: ${toArabicDigits(_rounds)}  •  اليوم: ${toArabicDigits(_today)}',
                style: GoogleFonts.cairo(fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                for (final t in const [33, 99, 100, 1000])
                  ChoiceChip(
                    label: Text(toArabicDigits(t)),
                    selected: _target == t,
                    selectedColor: AppColors.gold.withOpacity(0.35),
                    onSelected: (_) {
                      setState(() {
                        _target = t;
                        _count = 0;
                      });
                      _save();
                    },
                  ),
                ActionChip(label: const Text('مخصص'), onPressed: _customTarget),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                    onPressed: _undo,
                    icon: const Icon(Icons.undo_rounded),
                    label: const Text('تراجع')),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('تصفير')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
