import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/services/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/geo_widgets.dart';
import '../shell/main_shell.dart';

class _Slide {
  final IconData icon;
  final String title;
  final String body;
  final List<Color> colors;
  const _Slide(this.icon, this.title, this.body, this.colors);
}

const _slides = <_Slide>[
  _Slide(
    Icons.menu_book_rounded,
    'القرآن الكريم بين يديك',
    'اقرأ السور كاملة بالرسم العثماني، واحفظ موضع قراءتك لتكمل من حيث توقفت. تُحفظ السور بعد أول تحميل لتقرأها دون إنترنت.',
    [Color(0xFF0B6B57), Color(0xFF053B30)],
  ),
  _Slide(
    Icons.access_time_filled_rounded,
    'مواقيت الصلاة والأذكار',
    'اعرف الصلاة القادمة والوقت المتبقي لها، وداوم على أذكار الصباح والمساء وبعد الصلاة بمصادرها.',
    [Color(0xFF065F46), Color(0xFF04201B)],
  ),
  _Slide(
    Icons.blur_circular_rounded,
    'مسبحتك الإلكترونية',
    'سبّح بلمسة واحدة، واحفظ عدّك ويومك، وتعمل المسبحة دون الحاجة إلى إنترنت.',
    [Color(0xFF0F766E), Color(0xFF053B30)],
  ),
];

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  final _pc = PageController();
  late final AnimationController _spin =
      AnimationController(vsync: this, duration: const Duration(seconds: 24))
        ..repeat();
  int _index = 0;

  @override
  void dispose() {
    _pc.dispose();
    _spin.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await AppSettings.setOnboarded();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeRoute<void>(const MainShell()));
  }

  void _next() {
    if (_index == _slides.length - 1) {
      _finish();
    } else {
      _pc.nextPage(
          duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _slides.length - 1;
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _slides[_index].colors,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  opacity: last ? 0 : 1,
                  child: TextButton(
                    onPressed: last ? null : _finish,
                    child: const Text('تخطي',
                        style: TextStyle(color: Colors.white70, fontSize: 15)),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pc,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => _SlideView(slide: _slides[i], spin: _spin),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: active ? 28 : 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.gold : Colors.white30,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                }),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: AppColors.deepGreen,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                    ),
                    onPressed: _next,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        last ? 'ابدأ الآن' : 'التالي',
                        key: ValueKey<bool>(last),
                        style: GoogleFonts.cairo(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  final _Slide slide;
  final Animation<double> spin;
  const _SlideView({required this.slide, required this.spin});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 280,
            height: 280,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: spin,
                  builder: (_, __) => CustomPaint(
                    size: const Size(280, 280),
                    painter: GeoStarPainter(spin.value, AppColors.gold),
                  ),
                ),
                GlassCard(
                  radius: 70,
                  padding: const EdgeInsets.all(34),
                  child: Icon(slide.icon, size: 68, color: AppColors.softGold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.amiri(
                fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          const SizedBox(height: 14),
          Text(
            slide.body,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontSize: 16, height: 1.8, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
