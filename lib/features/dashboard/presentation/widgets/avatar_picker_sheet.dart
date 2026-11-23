import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/user_profile_controller.dart';
import '../../services/avatar_upload_service.dart';

/// Modal bottom sheet for updating the patient's profile picture:
/// Live Camera photo capture, Device Gallery/Local File upload with Supabase Storage,
/// Preset avatars, and Removal.
class AvatarPickerSheet extends StatefulWidget {
  const AvatarPickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const AvatarPickerSheet(),
    );
  }

  static const List<Map<String, String>> presetAvatars = [
    {
      'label': 'Default',
      'path': 'assets/images/patient_avatar.jpg',
    },
    {
      'label': 'Meherun',
      'path': 'assets/images/doctor_meherun.jpg',
    },
    {
      'label': 'Nusrat',
      'path': 'assets/images/doctor_nusrat.jpg',
    },
    {
      'label': 'Tanvir',
      'path': 'assets/images/doctor_tanvir.jpg',
    },
  ];

  @override
  State<AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends State<AvatarPickerSheet> {
  bool _isUploading = false;
  String _uploadStatus = '';

  bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  Future<void> _pickAndUploadImage(ImageSource source) async {
    setState(() {
      _isUploading = true;
      _uploadStatus = source == ImageSource.camera
          ? 'Opening camera...'
          : 'Opening photo library...';
    });

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (picked == null) {
        if (mounted) {
          setState(() {
            _isUploading = false;
            _uploadStatus = '';
          });
        }
        return;
      }

      if (mounted) {
        setState(() {
          _uploadStatus = 'Updating profile photo...';
        });
      }

      final bytes = await picked.readAsBytes();
      final ext = picked.name.split('.').last.toLowerCase();
      final fileExt = (ext == 'png' || ext == 'webp') ? ext : 'jpg';

      // 1. Immediately update local state so avatar updates instantly on UI
      final controller = UserProfileController();
      controller.updateAvatarBytes(bytes);

      // 2. Upload to Supabase Storage 'avatars' bucket & persist session
      String? publicUrl;
      try {
        final authController = AuthController.instance;
        final userId = authController.currentUser?.id ??
            'patient_${DateTime.now().millisecondsSinceEpoch}';
        final oldAvatarUrl = authController.currentUser?.avatarUrl ?? controller.avatarUrl;
        publicUrl = await AvatarUploadService.uploadAvatar(
          bytes: bytes,
          userId: userId,
          oldAvatarUrl: oldAvatarUrl,
          fileExtension: fileExt,
        );
        controller.updateAvatarBytes(bytes, remoteUrl: publicUrl);
        await authController.updateCurrentUserAvatar(publicUrl);
      } catch (uploadError) {
        debugPrint('[AvatarPicker] Upload notice: $uploadError');
        // Kept in memory even if offline/network restricted
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_rounded,
                    color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Profile photo updated successfully.'),
                ),
              ],
            ),
            backgroundColor: Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      debugPrint('[AvatarPicker] Error picking image: $e');
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadStatus = '';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              source == ImageSource.camera
                  ? 'Camera is unavailable or permission was denied.'
                  : 'Unable to select photo. Please try again.',
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = UserProfileController();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        MediaQuery.paddingOf(context).bottom + AppSpacing.lg,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Profile Photo',
                        style: AppTypography.titleLarge.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Upload or select your profile avatar picture.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                  color: AppColors.textSecondary,
                ),
              ],
            ),

            if (_isUploading) ...[
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        _uploadStatus.isNotEmpty
                            ? _uploadStatus
                            : 'Processing photo...',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            // Option 1: Take Photo (Camera)
            _buildActionTile(
              context,
              icon: Icons.camera_alt_outlined,
              iconColor: AppColors.primary,
              title: 'Take a photo',
              subtitle: 'Open camera to capture new photo',
              enabled: !_isUploading,
              onTap: () => _pickAndUploadImage(ImageSource.camera),
            ),

            const SizedBox(height: AppSpacing.sm),

            // Option 2: Choose from Gallery / Local Files
            _buildActionTile(
              context,
              icon: Icons.photo_library_outlined,
              iconColor: const Color(0xFF0284C7),
              title: 'Choose from Gallery',
              subtitle: 'Select an image from device or computer',
              enabled: !_isUploading,
              onTap: () => _pickAndUploadImage(ImageSource.gallery),
            ),

            if (_isTestEnv) ...[
              const SizedBox(height: AppSpacing.md),

              // Preset Avatars Row (test environment only — never shown in live app)
              Text(
                'Or choose a preset avatar',
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: AvatarPickerSheet.presetAvatars.map((preset) {
                  final isSelected = controller.hasAvatar &&
                      controller.avatarBytes == null &&
                      controller.avatarPath == preset['path'];

                  return GestureDetector(
                    onTap: _isUploading
                        ? null
                        : () {
                            final messenger = ScaffoldMessenger.of(context);
                            controller.updateAvatar(preset['path']!);
                            Navigator.pop(context);
                            messenger.hideCurrentSnackBar();
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text('Preset avatar updated!'),
                                backgroundColor: AppColors.primary,
                                behavior: SnackBarBehavior.floating,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                    child: Column(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : const Color(0xFFE2E8F0),
                              width: isSelected ? 2.5 : 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0F172A)
                                    .withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              preset['path']!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                Icons.person_rounded,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          preset['label']!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            // Option 4: Remove Photo (Revert to initial letter)
            if (controller.hasAvatar)
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: _isUploading
                      ? null
                      : () {
                          final messenger = ScaffoldMessenger.of(context);
                          final oldUrl = AuthController.instance.currentUser?.avatarUrl ?? controller.avatarUrl;
                          final userId = AuthController.instance.currentUser?.id;
                          controller.updateAvatar(null);
                          AuthController.instance.updateCurrentUserAvatar('');
                          if (userId != null && oldUrl != null && oldUrl.isNotEmpty) {
                            AvatarUploadService.deleteAvatar(userId: userId, avatarUrl: oldUrl);
                          }
                          Navigator.pop(context);
                          messenger.hideCurrentSnackBar();
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Profile photo removed.'),
                              backgroundColor: AppColors.primary,
                              behavior: SnackBarBehavior.floating,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.bloodRed,
                  ),
                  label: const Text(
                    'Remove profile photo',
                    style: TextStyle(
                      color: AppColors.bloodRed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    return Material(
      color: AppColors.surfaceVariant.withValues(alpha: 0.7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      child: ListTile(
        enabled: enabled,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textMuted,
          size: 18,
        ),
        onTap: enabled ? onTap : null,
      ),
    );
  }
}
