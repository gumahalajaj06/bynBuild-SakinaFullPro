import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/services/prayer_service.dart';
import '../../core/services/quran_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/geo_widgets.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حول التطبيق')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Image.asset('assets/branding/icons/app_icon.png',
                  width: 120, height: 120),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text('سَكينة | SAKINAH',
                style: GoogleFonts.amiri(fontSize: 30, fontWeight: FontWeight.w700)),
          ),
          Center(
            child: Text('رفيقك إلى الطمأنينة والإيمان',
                style: GoogleFonts.cairo(color: AppColors.gold)),
          ),
          const SizedBox(height: 18),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('الإصدار: 1.0.0 (1)', style: GoogleFonts.cairo()),
                const SizedBox(height: 4),
                Text('المطور: جمعه العجاج | Gumah Alajaj', style: GoogleFonts.cairo()),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SurfaceCard(
            child: Text(
              'نسأل الله أن يجعل هذا العمل خالصاً لوجهه الكريم، وأن ينفع به المسلمين، وأن يجعله صدقة جارية عن محمد نصار العجاج، وأن يحفظ عامر جمعه العجاج.',
              style: GoogleFonts.amiri(fontSize: 20, height: 2),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 14),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مصادر البيانات',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(QuranService.attribution),
                Text(PrayerService.attribution),
                const Text('الأذكار: كتب السنة المذكورة في كل ذكر'),
                const SizedBox(height: 6),
                Text('تتطلب بعض البيانات اتصالاً بالإنترنت عند أول استخدام، ثم تُحفظ للاستخدام دون اتصال.',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: Text('Developed with care by Gumah Alajaj.',
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
