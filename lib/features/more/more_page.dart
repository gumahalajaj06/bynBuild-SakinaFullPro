import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/geo_widgets.dart';
import '../about/about_page.dart';
import '../sadaqah/sadaqah_page.dart';
import '../settings/settings_page.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String title, String sub, Widget page) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SurfaceCard(
            onTap: () => Navigator.of(context).push(fadeRoute<void>(page)),
            child: Row(children: [
              Icon(icon, color: AppColors.gold, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: GoogleFonts.cairo(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    Text(sub, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded),
            ]),
          ),
        );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text('المزيد',
                style: GoogleFonts.amiri(fontSize: 28, fontWeight: FontWeight.w700)),
          ),
          item(Icons.volunteer_activism_rounded, 'صدقة جارية ودعاء',
              'أدعية للوالدين والأبناء', const SadaqahPage()),
          item(Icons.settings_rounded, 'الإعدادات', 'المظهر، الموقع، طريقة الحساب',
              const SettingsPage()),
          item(Icons.info_outline_rounded, 'حول التطبيق', 'الإصدار والمصادر',
              const AboutPage()),
        ],
      ),
    );
  }
}
