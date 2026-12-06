import 'package:flutter/material.dart';

import '../../core/services/app_settings.dart';
import '../../core/services/prayer_service.dart';
import '../../core/theme/app_theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _city = TextEditingController(text: AppSettings.city);
  late final TextEditingController _country = TextEditingController(text: AppSettings.country);
  late int _method = PrayerService.methods.containsKey(AppSettings.method)
      ? AppSettings.method
      : 4;

  @override
  void dispose() {
    _city.dispose();
    _country.dispose();
    super.dispose();
  }

  Future<void> _saveLocation() async {
    final c = _city.text.trim();
    final k = _country.text.trim();
    if (c.isEmpty || k.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('أدخل المدينة والدولة بالإنجليزية')));
      return;
    }
    await AppSettings.setLocation(c, k, _method);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم حفظ الموقع')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('المظهر', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: AppSettings.themeMode,
            builder: (_, mode, __) => SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.light, label: Text('فاتح')),
                ButtonSegment(value: ThemeMode.dark, label: Text('داكن')),
                ButtonSegment(value: ThemeMode.system, label: Text('تلقائي')),
              ],
              selected: {mode},
              onSelectionChanged: (s) => AppSettings.setTheme(s.first),
            ),
          ),
          const SizedBox(height: 24),
          const Text('موقع مواقيت الصلاة',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(
            controller: _city,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
                labelText: 'المدينة (بالإنجليزية)', hintText: 'Makkah',
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _country,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
                labelText: 'الدولة (بالإنجليزية)', hintText: 'Saudi Arabia',
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            value: _method,
            decoration: const InputDecoration(
                labelText: 'طريقة الحساب', border: OutlineInputBorder()),
            items: PrayerService.methods.entries
                .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                .toList(),
            onChanged: (v) => setState(() => _method = v ?? 4),
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.emerald, minimumSize: const Size.fromHeight(48)),
            onPressed: _saveLocation,
            child: const Text('حفظ'),
          ),
          const SizedBox(height: 8),
          Text('ملاحظة: يُحسب الوقت المتبقي حسب توقيت جهازك، فاختر مدينة تقع في نفس منطقتك الزمنية.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 24),
          const Text('البيانات', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await AppSettings.clearCaches();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('تم مسح البيانات المخزنة (ستُحمَّل مجدداً عند الحاجة)')));
              }
            },
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('مسح بيانات القرآن والمواقيت المخزنة'),
          ),
        ],
      ),
    );
  }
}
