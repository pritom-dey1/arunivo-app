import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

/// Doctor Settings & Practice Preferences Tab:
///
/// Features:
/// - Doctor credentials and BMDC registration badge.
/// - Visiting hours, fees, and telemedicine chamber toggles.
/// - Notification and security preferences.
/// - Direct logout action.
class DoctorSettingsDashboardTab extends StatefulWidget {
  final VoidCallback? onLogout;

  const DoctorSettingsDashboardTab({super.key, this.onLogout});

  @override
  State<DoctorSettingsDashboardTab> createState() =>
      _DoctorSettingsDashboardTabState();
}

class _DoctorSettingsDashboardTabState
    extends State<DoctorSettingsDashboardTab> {
  bool _newAppointmentAlerts = true;
  bool _patientMessageAlerts = true;
  bool _urgentCasePriorityAlerts = true;
  bool _soundAndVibration = true;

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthController.instance.currentUser;
    final doctorName = currentUser?.fullName.isNotEmpty == true
        ? (currentUser!.fullName.startsWith('Dr.')
            ? currentUser.fullName
            : 'Dr. ${currentUser.fullName}')
        : 'Dr. Tanvir Rahman';
    final doctorEmail = currentUser?.email ?? 'dr.tanvir@arunivo.com';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        100, // padding for floating bottom bar
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Doctor Profile Glass Card
              GlassCard(
                borderRadius: 22,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.primaryContainer,
                          child: Text(
                            doctorName
                                .split(' ')
                                .map((p) => p.isNotEmpty ? p[0] : '')
                                .take(2)
                                .join(),
                            style: AppTypography.titleMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      doctorName,
                                      style: AppTypography.titleMedium.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.navy,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                doctorEmail,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'BMDC Reg No: BMDC-A-87291',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: const Color(0xFF047857),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Practice & Chamber Settings
              Text(
                'Clinical Practice',
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              GlassCard(
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.schedule_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: const Text('Visiting Hours'),
                      subtitle: const Text('Mon - Fri • 04:00 PM - 09:00 PM'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Visiting schedule editor will open soon.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCCFBF1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.location_on_outlined,
                          color: Color(0xFF0D9488),
                          size: 20,
                        ),
                      ),
                      title: const Text('Primary Chamber Location'),
                      subtitle: const Text('Labaid Specialized Hospital, Dhanmondi'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Location settings will open soon.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.payments_outlined,
                          color: Color(0xFFD97706),
                          size: 20,
                        ),
                      ),
                      title: const Text('Consultation Fee'),
                      subtitle: const Text('৳ 1,000 (New) • ৳ 700 (Follow-up)'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Fee structure editor will open soon.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Notifications Settings
              Text(
                'Notifications & Alerts',
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              GlassCard(
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _newAppointmentAlerts,
                      onChanged: (val) => setState(() => _newAppointmentAlerts = val),
                      title: const Text('New Patient Booking Alerts'),
                      subtitle: const Text('Immediate notification when patient books'),
                      activeThumbColor: AppColors.primary,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: _urgentCasePriorityAlerts,
                      onChanged: (val) => setState(() => _urgentCasePriorityAlerts = val),
                      title: const Text('Urgent Symptom Alerts'),
                      subtitle: const Text('High priority notification for critical cases'),
                      activeThumbColor: AppColors.primary,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: _patientMessageAlerts,
                      onChanged: (val) => setState(() => _patientMessageAlerts = val),
                      title: const Text('Patient Direct Messages'),
                      subtitle: const Text('In-app messaging and prescription queries'),
                      activeThumbColor: AppColors.primary,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: _soundAndVibration,
                      onChanged: (val) => setState(() => _soundAndVibration = val),
                      title: const Text('Sound & Vibration'),
                      activeThumbColor: AppColors.primary,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Security & Telemedicine Guidelines
              Text(
                'Security & Guidelines',
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              GlassCard(
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.lock_outline_rounded, color: AppColors.navy),
                      title: const Text('Change Password'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Password update will be available soon.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: const Icon(Icons.policy_outlined, color: AppColors.navy),
                      title: const Text('BMDC Telemedicine Guidelines'),
                      trailing: const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.textMuted),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Opening BMDC regulatory guidelines...'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Setting Tab Logout Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  key: const Key('doctor_dashboard_setting_logout_button'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  onPressed: widget.onLogout,
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text(
                    'Log out from Doctor Session',
                    style: TextStyle(fontWeight: FontWeight.w700),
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
