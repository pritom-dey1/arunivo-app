import 'package:flutter/material.dart';

/// Arunivo design system color palette derived directly from the official brand logo.
///
/// The palette balances the vibrant royal blue and medical teal of the brand logo
/// with high-contrast slate navy and clean, accessible neutral surfaces.
abstract class AppColors {
  // Brand Primary (Royal Blue from the lettermark 'A')
  static const Color primary = Color(0xFF2668E0);
  static const Color primaryDark = Color(0xFF1B4FB3);
  static const Color primaryLight = Color(0xFF4C85EB);
  static const Color primaryContainer = Color(0xFFEEF4FF);
  static const Color onPrimaryContainer = Color(0xFF0F3277);

  // Brand Secondary (Medical Teal / Sea Green from the cross & stethoscope swoosh)
  static const Color secondary = Color(0xFF1AAB9C);
  static const Color secondaryDark = Color(0xFF138579);
  static const Color secondaryLight = Color(0xFF38C5B6);
  static const Color secondaryContainer = Color(0xFFE6F7F5);
  static const Color onSecondaryContainer = Color(0xFF0A4F48);

  // Brand Accent (Deep Midnight Navy from the logo wordmark and lower swoosh)
  static const Color navy = Color(0xFF111E2F);
  static const Color navyLight = Color(0xFF1E2E44);

  // Neutrals & Surfaces
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color surfaceHover = Color(0xFFE2E8F0);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color borderSubtle = Color(0xFFE2E8F0);
  static const Color borderFocus = Color(0xFF2668E0);

  // Typography & Text Contrast
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Blood Support & Emergency Accent (Dignified, restrained red)
  static const Color bloodRed = Color(0xFFDC2626);
  static const Color bloodRedContainer = Color(0xFFFEF2F2);
  static const Color onBloodRedContainer = Color(0xFF991B1B);

  // Semantics & Badges
  static const Color success = Color(0xFF059669);
  static const Color successContainer = Color(0xFFECFDF5);
  static const Color onSuccessContainer = Color(0xFF065F46);

  static const Color warning = Color(0xFFD97706);
  static const Color warningContainer = Color(0xFFFFFBEB);
  static const Color onWarningContainer = Color(0xFF92400E);

  static const Color error = Color(0xFFEF4444);
  static const Color errorContainer = Color(0xFFFEF2F2);
  static const Color onErrorContainer = Color(0xFFB91C1C);
}
