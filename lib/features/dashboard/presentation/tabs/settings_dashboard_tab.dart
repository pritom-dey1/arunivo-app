import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../data/user_profile_controller.dart';
import '../widgets/avatar_picker_sheet.dart';
import '../widgets/location_edit_sheet.dart';
import '../widgets/profile_edit_sheet.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/screens/auth_screen.dart';

/// Tab 4: Settings and preferences for Patient Dashboard.
///
/// Features:
/// - Hero Profile Glass Card displaying avatar, name, age, blood group, location,
///   with instant edit modal sheets for photo, profile details, and address.
/// - Account section with personal information, location, and contact cards.
/// - Notification management switches with instant feedback.
/// - Privacy & Support section.
/// - Interactive logout confirmation dialog returning to the home screen.
class SettingsDashboardTab extends StatefulWidget {
  final VoidCallback? onLogout;

  const SettingsDashboardTab({
    super.key,
    this.onLogout,
  });

  @override
  State<SettingsDashboardTab> createState() => _SettingsDashboardTabState();
}

class _SettingsDashboardTabState extends State<SettingsDashboardTab> {
  // Local preview notification toggles
  bool _appointmentReminders = true;
  bool _bloodUrgencyAlerts = true;
  bool _consultationUpdates = true;
  bool _promotionalUpdates = false;

  final _profileController = UserProfileController();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _profileController,
      builder: (context, _) {
        final profile = _profileController;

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Active',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // ==========================================
                  // HERO PROFILE GLASS CARD
                  // ==========================================
                  GlassCard(
                    accentColor: AppColors.primary,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Profile Avatar with edit camera badge
                            Semantics(
                              label: 'Change profile picture',
                              button: true,
                              child: GestureDetector(
                                onTap: () => AvatarPickerSheet.show(context),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppColors.primary,
                                            Color(0xFF0EA5E9),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primary
                                                .withValues(alpha: 0.25),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      padding: const EdgeInsets.all(2.5),
                                      child: ClipOval(
                                        child: (profile.hasAvatar &&
                                                profile.avatarPath.isNotEmpty)
                                            ? Image.asset(
                                                profile.avatarPath,
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (context, error, stackTrace) {
                                                  return Container(
                                                    color: AppColors
                                                        .primaryContainer,
                                                    alignment: Alignment.center,
                                                    child: Text(
                                                      profile.fullName.isNotEmpty
                                                          ? profile.fullName[0]
                                                              .toUpperCase()
                                                          : 'R',
                                                      style: AppTypography
                                                          .titleLarge
                                                          .copyWith(
                                                        color:
                                                            AppColors.primary,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              )
                                            : Container(
                                                color:
                                                    AppColors.primaryContainer,
                                                alignment: Alignment.center,
                                                child: Text(
                                                  profile.fullName.isNotEmpty
                                                      ? profile.fullName[0]
                                                          .toUpperCase()
                                                      : 'R',
                                                  style: AppTypography
                                                      .titleLarge
                                                      .copyWith(
                                                    color: AppColors.primary,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.15),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt_rounded,
                                          size: 13,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),

                            // Profile Name, Age, Blood, Location
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          profile.fullName,
                                          style: AppTypography.titleMedium
                                              .copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.navy,
                                            fontSize: 17,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      InkWell(
                                        onTap: () =>
                                            ProfileEditSheet.show(context),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceVariant
                                                .withValues(alpha: 0.8),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                              color: AppColors.borderSubtle,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.edit_outlined,
                                                size: 13,
                                                color: AppColors.primary,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Edit',
                                                style: AppTypography.bodySmall
                                                    .copyWith(
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 11.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),

                                  // Age & Blood Group tags
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      _buildProfileTag(
                                        label: '${profile.age} Yrs',
                                        icon: Icons.cake_outlined,
                                        color: AppColors.primary,
                                      ),
                                      _buildProfileTag(
                                        label: profile.bloodGroup,
                                        icon: Icons.water_drop_outlined,
                                        color: AppColors.bloodRed,
                                      ),
                                      _buildProfileTag(
                                        label: profile.gender,
                                        icon: Icons.person_outline_rounded,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),

                                  // Location Row
                                  GestureDetector(
                                    onTap: () =>
                                        LocationEditSheet.show(context),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on_rounded,
                                          size: 14,
                                          color: AppColors.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            '${profile.area}, ${profile.district}',
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                              color: AppColors.textSecondary,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 12,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          size: 14,
                                          color: AppColors.textMuted,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.md),
                        const Divider(height: 1, color: AppColors.borderSubtle),
                        const SizedBox(height: AppSpacing.sm),

                        // 3 Quick Action touchpoints
                        Row(
                          children: [
                            Expanded(
                              child: _buildQuickActionButton(
                                icon: Icons.photo_camera_outlined,
                                label: 'Change Photo',
                                onTap: () => AvatarPickerSheet.show(context),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _buildQuickActionButton(
                                icon: Icons.badge_outlined,
                                label: 'Edit Info',
                                onTap: () => ProfileEditSheet.show(context),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _buildQuickActionButton(
                                icon: Icons.map_outlined,
                                label: 'Set Location',
                                onTap: () => LocationEditSheet.show(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ==========================================
                  // GROUP 1: ACCOUNT
                  // ==========================================
                  _buildSectionHeader('Account'),
                  const SizedBox(height: AppSpacing.xs),
                  GlassCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _buildSettingsTile(
                          icon: Icons.person_outline_rounded,
                          title: 'Personal Information',
                          subtitle:
                              '${profile.fullName} • ${profile.age} Yrs • ${profile.gender} (${profile.bloodGroup})',
                          onTap: () => ProfileEditSheet.show(context),
                        ),
                        const Divider(height: 1, color: AppColors.borderSubtle),
                        _buildSettingsTile(
                          icon: Icons.place_outlined,
                          title: 'Location & Address',
                          subtitle:
                              '${profile.area}, ${profile.district}, Bangladesh',
                          onTap: () => LocationEditSheet.show(context),
                        ),
                        const Divider(height: 1, color: AppColors.borderSubtle),
                        _buildSettingsTile(
                          icon: Icons.phone_outlined,
                          title: 'Contact Information',
                          subtitle:
                              '${profile.phone} • ${profile.email}',
                          onTap: () => _showContactInformation(context),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ==========================================
                  // GROUP 2: PREFERENCES (NOTIFICATIONS)
                  // ==========================================
                  _buildSectionHeader('Preferences'),
                  const SizedBox(height: AppSpacing.xs),
                  GlassCard(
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
                          secondary: Container(
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: AppSpacing.roundedSm,
                            ),
                            child: const Icon(
                              Icons.notifications_active_outlined,
                              color: AppColors.primary,
                              size: 20,
                            ),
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
                          secondary: Container(
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            decoration: BoxDecoration(
                              color: AppColors.bloodRed.withValues(alpha: 0.1),
                              borderRadius: AppSpacing.roundedSm,
                            ),
                            child: const Icon(
                              Icons.water_drop_outlined,
                              color: AppColors.bloodRed,
                              size: 20,
                            ),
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
                          value: _consultationUpdates,
                          onChanged: (val) {
                            setState(() => _consultationUpdates = val);
                            _showToggleSnackbar(
                              'Consultation alerts ${val ? "enabled" : "disabled"} (Local demo setting)',
                            );
                          },
                          secondary: Container(
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withValues(alpha: 0.1),
                              borderRadius: AppSpacing.roundedSm,
                            ),
                            child: const Icon(
                              Icons.medical_services_outlined,
                              color: AppColors.secondary,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            'Doctor Consultation Updates',
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'Prescription releases, lab orders, and doctor messages',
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
                          secondary: Container(
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: AppSpacing.roundedSm,
                            ),
                            child: const Icon(
                              Icons.mail_outline_rounded,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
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

                  // ==========================================
                  // GROUP 3: PRIVACY & SUPPORT
                  // ==========================================
                  _buildSectionHeader('Privacy & Support'),
                  const SizedBox(height: AppSpacing.xs),
                  GlassCard(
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

                  // ==========================================
                  // GROUP 4: SESSION ACTIONS (LOGOUT)
                  // ==========================================
                  _buildSectionHeader('Session Actions'),
                  const SizedBox(height: AppSpacing.xs),
                  GlassCard(
                    accentColor: AppColors.error,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.12),
                              borderRadius: AppSpacing.roundedSm,
                            ),
                            child: const Icon(
                              Icons.logout_rounded,
                              color: AppColors.error,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            'Log out',
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.error,
                            ),
                          ),
                          subtitle: Text(
                            'Sign out from your Arunivo patient profile session',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 15,
                            color: AppColors.error,
                          ),
                          onTap: () => _confirmLogout(context),
                        ),
                        const Divider(height: 1, color: AppColors.borderSubtle),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: AppSpacing.roundedSm,
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            'Delete Account (Unavailable in demo)',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            'Destructive account deletion is disabled in demo mode',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.lock_outline,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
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
      },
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

  Widget _buildProfileTag({
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3.5),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.borderSubtle,
              width: 0.9,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: AppColors.primary),
              const SizedBox(height: 3),
              Text(
                label,
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                  color: AppColors.navy,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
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

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: AppColors.error,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text('Confirm Logout'),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to log out of your Arunivo patient session? You can return anytime.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final messenger = ScaffoldMessenger.of(context);
              final onLogout = widget.onLogout;
              final navigator = Navigator.of(context);

              Navigator.pop(dialogContext);
              AuthController.instance.signOut();

              messenger.showSnackBar(
                const SnackBar(
                  content: Text('Logged out successfully.'),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 2),
                ),
              );

              if (onLogout != null) {
                onLogout();
              } else {
                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const AuthScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Log out'),
          ),
        ],
      ),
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

  void _showContactInformation(BuildContext context) {
    final profile = _profileController;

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
                'Local contact credentials used for appointment and consultation coordination.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.borderSubtle),
              const SizedBox(height: AppSpacing.md),
              _buildInfoRow('Mobile Phone', profile.phone),
              _buildInfoRow('Email Address', profile.email),
              _buildInfoRow('Primary Area', profile.area),
              _buildInfoRow('District', '${profile.district}, Bangladesh'),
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
