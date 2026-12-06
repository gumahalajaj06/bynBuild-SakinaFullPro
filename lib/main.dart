import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/app_settings.dart';
import 'core/services/prefs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Prefs.init();
  AppSettings.load();
  runApp(const SakinahApp());
}
