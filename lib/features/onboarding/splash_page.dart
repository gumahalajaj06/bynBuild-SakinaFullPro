import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/services/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/geo_widgets.dart';
import '../shell/main_shell.dart';
import 'onboarding_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
        ..forward();

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(fadeRoute<void>(
          AppSettings.onboarded ? const MainShell() : const OnboardingPage()));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.emerald, AppColors.deepGreen, AppColors.night],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = Curves.easeOutCubic.transform(_c.value);
              return Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 260,
                      height: 260,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(260, 260),
                            painter: GeoStarPainter(_c.value, AppColors.gold),
                          ),
                          Transform.scale(
                            scale: 0.7 + 0.3 * t,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: Image.asset(
                                'assets/branding/icons/app_icon.png',
                                width: 130,
                                height: 130,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('سَكينة',
                        style: GoogleFonts.amiri(
                            fontSize: 48,
                            fontWeight: FontWeight.w700,
                            color: AppColors.softGold)),
                    const SizedBox(height: 6),
                    Text('رفيقك إلى الطمأنينة والإيمان',
                        style: GoogleFonts.cairo(
                            fontSize: 15, color: Colors.white70)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
