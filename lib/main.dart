import 'package:flutter/material.dart';

import 'app/main_shell.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ArunivoApp());
}

/// Root widget configuring Arunivo branding, Material 3 theme, and main navigation shell.
class ArunivoApp extends StatelessWidget {
  const ArunivoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arunivo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainShell(),
    );
  }
}
