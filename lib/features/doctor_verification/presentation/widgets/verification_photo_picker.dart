import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Interactive Profile Photo demo picker for Doctor Verification onboarding.
///
/// Complies with strict demo scope:
/// - No camera/gallery device permissions requested
/// - Clearly labeled demo selection dialog with sample local avatars
class VerificationPhotoPicker extends StatelessWidget {
  final String? selectedPhotoPath;
  final String? selectedPhotoLabel;
  final ValueChanged<Map<String, String>> onPhotoSelected;
  final String? errorText;

  const VerificationPhotoPicker({
    super.key,
    required this.selectedPhotoPath,
    required this.selectedPhotoLabel,
    required this.onPhotoSelected,
    this.errorText,
  });

  static const List<Map<String, String>> demoAvatars = [
    {
      'label': 'Dr. Tanvir Rahman',
      'path': 'assets/images/doctor_tanvir.jpg',
      'role': 'Cardiologist',
    },
    {
      'label': 'Dr. Meherun Nesa',
      'path': 'assets/images/doctor_meherun.jpg',
      'role': 'Gynecologist',
    },
    {
      'label': 'Dr. Nusrat Jahan',
      'path': 'assets/images/doctor_nusrat.jpg',
      'role': 'Pediatrician',
    },
    {
      'label': 'Dr. Kamrul Hasan',
      'path': 'assets/images/doctor_kamrul.jpg',
      'role': 'General Physician',
    },
    {
      'label': 'Dr. Rafiqul Islam',
      'path': 'assets/images/doctor_rafiqul.jpg',
      'role': 'Orthopedic',
    },
    {
      'label': 'Dr. Ziaul Haque',
      'path': 'assets/images/doctor_ziaul.jpg',
      'role': 'Neurologist',
    },
  ];

  void _showDemoPhotoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.account_box_outlined,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text(
                'Demo Profile Photo',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'UI Preview Only: Select a sample profile avatar for your verification submission preview.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Select Sample Doctor Portrait:',
              style: AppTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.maxFinite,
              height: 240,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: demoAvatars.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = demoAvatars[index];
                  final isChosen = selectedPhotoPath == item['path'];

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    leading: CircleAvatar(
                      radius: 20,
                      backgroundImage: AssetImage(item['path']!),
                    ),
                    title: Text(
                      item['label']!,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    subtitle: Text(
                      item['role']!,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    trailing: isChosen
                        ? const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20)
                        : const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textMuted),
                    onTap: () {
                      Navigator.pop(dialogCtx);
                      onPhotoSelected(item);
                    },
                  );
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = selectedPhotoPath != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Profile Photo',
              style: AppTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const Text(
              ' *',
              style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          'Upload a formal, clear medical headshot for your doctor badge',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Photo row
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: errorText != null ? AppColors.error : AppColors.borderLight,
              width: errorText != null ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              // Circular avatar placeholder
              GestureDetector(
                onTap: () => _showDemoPhotoDialog(context),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasPhoto ? Colors.white : AppColors.primaryContainer,
                        border: Border.all(
                          color: AppColors.primary,
                          width: 2.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: hasPhoto
                            ? Image.asset(
                                selectedPhotoPath!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(Icons.person, color: AppColors.primary),
                              )
                            : const Icon(
                                Icons.person_outline_rounded,
                                size: 30,
                                color: AppColors.primary,
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: -2,
                      right: -2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: AppSpacing.md),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasPhoto ? selectedPhotoLabel! : 'No photo selected',
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: hasPhoto ? AppColors.navy : AppColors.textPrimary,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasPhoto
                          ? 'Demo portrait selected for preview'
                          : 'JPEG or PNG format recommended',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 32,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _showDemoPhotoDialog(context),
                        icon: Icon(
                          hasPhoto ? Icons.sync_rounded : Icons.add_photo_alternate_outlined,
                          size: 14,
                        ),
                        label: Text(
                          hasPhoto ? 'Change Photo' : 'Add Photo',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        if (errorText != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.error_outline_rounded, size: 14, color: AppColors.error),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  errorText!,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

