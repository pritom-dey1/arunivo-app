import 'package:flutter/material.dart';

import 'core/config/firebase_push_config.dart';
import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/presentation/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  await FirebasePushConfig.initialize();
  runApp(const ArunivoApp());
}

/// Root widget configuring Arunivo branding, Material 3 theme, and animated splash entrance.
class ArunivoApp extends StatelessWidget {
  const ArunivoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arunivo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
