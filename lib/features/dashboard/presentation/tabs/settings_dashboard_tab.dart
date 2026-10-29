import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_card.dart';

/// Tab 5: Settings and preferences for Patient Dashboard.
class SettingsDashboardTab extends StatefulWidget {
  const SettingsDashboardTab({super.key});

  @override
  State<SettingsDashboardTab> createState() => _SettingsDashboardTabState();
}

class _SettingsDashboardTabState extends State<SettingsDashboardTab> {
  // Local preview notification toggles (explicitly local-only)
  bool _appointmentReminders = true;
  bool _bloodUrgencyAlerts = true;
  bool _promotionalUpdates = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Heading
              const Text(
                'Settings & preferences',
                style: AppTypography.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Account settings, notification controls, and legal terms',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Group 1: Account
              _buildSectionHeader('Account'),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _buildSettingsTile(
                      icon: Icons.person_outline_rounded,
                      title: 'Personal Information',
                      subtitle: 'Patient Guest • 29 Yrs • Male (Demo)',
                      onTap: () => _showPersonalInformation(context),
                    ),
                    const Divider(height: 1, color: AppColors.borderSubtle),
                    _buildSettingsTile(
                      icon: Icons.phone_outlined,
                      title: 'Contact Information',
                      subtitle: '+880 1812-345678 • Dhaka, Bangladesh',
                      onTap: () => _showContactInformation(context),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Group 2: Preferences
              _buildSectionHeader('Preferences'),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      value: _appointmentReminders,
                      onChanged: (val) {
                        setState(() => _appointmentReminders = val);
                        _showToggleSnackbar(
                          'Appointment reminders ${val ? "enabled" : "disabled"} (Local demo setting)',
                        );
                      },
                      secondary: const Icon(
                        Icons.notifications_active_outlined,
                        color: AppColors.primary,
                        size: 22,
                      ),
                      title: Text(
                        'Appointment Reminders',
                        style: AppTypography.titleSmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Reminders before confirmed video consultations',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      activeTrackColor: AppColors.primary,
                    ),
                    const Divider(height: 1, color: AppColors.borderSubtle),
                    SwitchListTile.adaptive(
                      value: _bloodUrgencyAlerts,
                      onChanged: (val) {
                        setState(() => _bloodUrgencyAlerts = val);
                        _showToggleSnackbar(
                          'Blood urgency alerts ${val ? "enabled" : "disabled"} (Local demo setting)',
                        );
                      },
                      secondary: const Icon(
                        Icons.water_drop_outlined,
                        color: AppColors.bloodRed,
                        size: 22,
                      ),
                      title: Text(
                        'Blood Urgency Alerts',
                        style: AppTypography.titleSmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Urgent matching blood requests in your district',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      activeTrackColor: AppColors.primary,
                    ),
                    const Divider(height: 1, color: AppColors.borderSubtle),
                    SwitchListTile.adaptive(
                      value: _promotionalUpdates,
                      onChanged: (val) {
                        setState(() => _promotionalUpdates = val);
                        _showToggleSnackbar(
                          'Community digests ${val ? "enabled" : "disabled"} (Local demo setting)',
                        );
                      },
                      secondary: const Icon(
                        Icons.mail_outline_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                      title: Text(
                        'Community Health Digests',
                        style: AppTypography.titleSmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Periodic editorial health wellness articles',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      activeTrackColor: AppColors.primary,
                    ),
                    const Divider(height: 1, color: AppColors.borderSubtle),
                    _buildSettingsTile(
                      icon: Icons.language_rounded,
                      title: 'Language / ভাষা',
                      subtitle: 'English (Default) • বাংলা (Preview)',
                      onTap: () => _showLanguagePreview(context),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Group 3: Privacy & Support
              _buildSectionHeader('Privacy & Support'),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _buildSettingsTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Information',
                      subtitle: 'How Arunivo safeguards your clinical records',
                      onTap: () => _showPrivacyNotice(context),
                    ),
                    const Divider(height: 1, color: AppColors.borderSubtle),
                    _buildSettingsTile(
                      icon: Icons.description_outlined,
                      title: 'Terms of Use',
                      subtitle:
                          'Directory scope, limitations, and user agreement',
                      onTap: () => _showTermsNotice(context),
                    ),
                    const Divider(height: 1, color: AppColors.borderSubtle),
                    _buildSettingsTile(
                      icon: Icons.info_outline_rounded,
                      title: 'About Arunivo',
                      subtitle:
                          'Version 1.0.0 (Prototype) • Nationwide Bangladesh',
                      onTap: () => _showAboutNotice(context),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Group 4: Account Actions (Demo preview)
              _buildSectionHeader('Session Actions'),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.textSecondary,
                      ),
                      title: const Text('Sign out (Demo mode)'),
                      subtitle: const Text(
                        'Authentication is not active in this prototype session',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.info_outline, size: 18),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Sign out is not applicable in this guest UI prototype session.',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, color: AppColors.borderSubtle),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.bloodRed,
                      ),
                      title: Text(
                        'Delete Account (Unavailable in demo)',
                        style: TextStyle(
                          color: AppColors.bloodRed.withValues(alpha: 0.8),
                        ),
                      ),
                      subtitle: const Text(
                        'Destructive account deletion is disabled in demo mode',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.lock_outline, size: 18),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Account deletion is disabled in this guest UI prototype.',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 96),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTypography.titleSmall.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: AppSpacing.roundedSm,
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
        size: 20,
      ),
      onTap: onTap,
    );
  }

  void _showToggleSnackbar(String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showPersonalInformation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Personal Information', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Demo Guest Profile for Arunivo Phase 4 prototype.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.borderSubtle),
              const SizedBox(height: AppSpacing.md),
              _buildInfoRow('Full Name', 'Patient Guest'),
              _buildInfoRow('Age', '29 Years'),
              _buildInfoRow('Gender', 'Male'),
              _buildInfoRow('Nationality', 'Bangladeshi'),
              _buildInfoRow('Session State', 'Local in-memory preview'),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showContactInformation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Contact Information', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Local mock contact credentials used for appointment coordination.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.borderSubtle),
              const SizedBox(height: AppSpacing.md),
              _buildInfoRow('Mobile Phone', '+880 1812-345678 (Demo)'),
              _buildInfoRow('Email Address', 'patient.guest@arunivo.demo'),
              _buildInfoRow('Primary Area', 'Panchlaish, Chattogram'),
              _buildInfoRow('District', 'Chattogram, Bangladesh'),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguagePreview(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Language Preference'),
        content: const Text(
          'Arunivo currently displays in English with localized Bangladeshi terminology. Full Bengali (বাংলা) localization is planned for a future phase.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Understood'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyNotice(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Privacy Information', style: AppTypography.titleLarge),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Arunivo prioritizes patient privacy and data sovereignty across Bangladesh.',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '• All appointment bookings and prescription previews in this milestone are stored strictly in local memory and are not transmitted to third parties.\n• Voluntary donor phone numbers are not exposed to the public.\n• Arunivo never collects National ID cards or sensitive biological records in this application.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTermsNotice(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Terms of Use', style: AppTypography.titleLarge),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Arunivo is an independent healthcare directory and appointment facilitator connecting patients, verified doctors, and voluntary donors across Bangladesh.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Important Scope Notice:\n• Arunivo is not an emergency medical responder, hospital, ambulance dispatcher, or licensed pharmacy.\n• Medical suitability for blood donation is assessed by certified medical professionals at official transfusion facilities.\n• Prescriptions shown are prototype demonstrations and are not legally valid without doctor signature and official chamber verification.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAboutNotice(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('About Arunivo', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Version 1.0.0 (Prototype) • Nationwide Bangladesh',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Arunivo connects patients, verified doctors, and voluntary blood donors across Bangladesh. It is an independent healthcare directory and appointment facilitator, not an emergency medical responder or pharmacy.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
