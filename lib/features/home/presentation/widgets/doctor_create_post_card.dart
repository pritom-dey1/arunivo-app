import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../community/presentation/widgets/create_community_post_sheet.dart';

/// Facebook-style interactive community post composer card for doctors.
///
/// Features doctor avatar, a pill-shaped input trigger, and quick media/topic
/// action buttons that seamlessly launch [CreateCommunityPostSheet].
class DoctorCreatePostCard extends StatelessWidget {
  const DoctorCreatePostCard({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthController.instance.currentUser;
    final doctorName = currentUser?.fullName.isNotEmpty == true
        ? (currentUser!.fullName.startsWith('Dr.')
            ? currentUser.fullName
            : 'Dr. ${currentUser.fullName}')
        : 'Dr. Practitioner';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E293B).withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 4),
            spreadRadius: -2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          // Top Input Trigger Row
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primaryContainer,
                child: Text(
                  doctorName.split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join(),
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: const Key('doctor_create_post_trigger_button'),
                    onTap: () => CreateCommunityPostSheet.show(context),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.borderLight,
                        ),
                      ),
                      child: Text(
                        'Share health advice or medical tips...',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: AppColors.borderLight),
          const SizedBox(height: 6),

          // Bottom Quick Action Buttons (Photo, Category, Write)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ActionButton(
                icon: Icons.photo_size_select_actual_outlined,
                iconColor: const Color(0xFF10B981),
                label: 'Photo / Media',
                onTap: () => CreateCommunityPostSheet.show(context),
              ),
              Container(height: 16, width: 1, color: AppColors.borderLight),
              _ActionButton(
                icon: Icons.label_outline_rounded,
                iconColor: const Color(0xFF3B82F6),
                label: 'Category',
                onTap: () => CreateCommunityPostSheet.show(context),
              ),
              Container(height: 16, width: 1, color: AppColors.borderLight),
              _ActionButton(
                icon: Icons.edit_note_rounded,
                iconColor: const Color(0xFFF59E0B),
                label: 'Write Post',
                onTap: () => CreateCommunityPostSheet.show(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

