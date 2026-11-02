import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../dashboard/presentation/screens/doctor_dashboard_screen.dart';

class DoctorPracticeToolsSection extends StatelessWidget {
  final VoidCallback? onToolTap;

  const DoctorPracticeToolsSection({super.key, this.onToolTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Clinical Practice Tools',
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _ToolTile(
                title: 'Digital Rx',
                subtitle: 'Draft & send prescriptions',
                icon: Icons.description_outlined,
                iconColor: AppColors.primary,
                bgColor: AppColors.primaryContainer,
                onTap: onToolTap ?? () => _navigateToDashboard(context),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _ToolTile(
                title: 'Chamber Timings',
                subtitle: 'Manage visit slots',
                icon: Icons.schedule_rounded,
                iconColor: const Color(0xFF0D9488),
                bgColor: const Color(0xFFCCFBF1),
                onTap: onToolTap ?? () => _navigateToDashboard(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _ToolTile(
                title: 'Patient Records',
                subtitle: 'History & lab reports',
                icon: Icons.folder_shared_outlined,
                iconColor: const Color(0xFF6366F1),
                bgColor: const Color(0xFFEEF2FF),
                onTap: onToolTap ?? () => _navigateToDashboard(context),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _ToolTile(
                title: 'BMDC Status',
                subtitle: 'License & credentials',
                icon: Icons.verified_user_outlined,
                iconColor: const Color(0xFFF59E0B),
                bgColor: const Color(0xFFFEF3C7),
                onTap: onToolTap ?? () => _navigateToDashboard(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _navigateToDashboard(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const DoctorDashboardScreen(),
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _ToolTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 18,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              style: AppTypography.titleSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

