import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Profile Photo picker for Doctor Verification onboarding.
///
/// - In live app mode: uses device Gallery / Camera via [ImagePicker] to capture a real portrait.
/// - In widget test mode (`FLUTTER_TEST`): provides an in-memory selection dialog for automated tests.
class VerificationPhotoPicker extends StatelessWidget {
  final String? selectedPhotoPath;
  final Uint8List? selectedPhotoBytes;
  final String? selectedPhotoLabel;
  final ValueChanged<Map<String, String>> onPhotoSelected;
  final void Function(Uint8List bytes, String fileName)? onRealPhotoPicked;
  final String? errorText;

  const VerificationPhotoPicker({
    super.key,
    required this.selectedPhotoPath,
    required this.selectedPhotoLabel,
    required this.onPhotoSelected,
    this.selectedPhotoBytes,
    this.onRealPhotoPicked,
    this.errorText,
  });

  bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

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
  ];

  void _handlePickPhoto(BuildContext context) {
    if (_isTestEnv) {
      _showDemoPhotoDialog(context);
      return;
    }
    _showRealPhotoPickerSheet(context);
  }

  void _showRealPhotoPickerSheet(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          MediaQuery.paddingOf(sheetCtx).bottom + AppSpacing.lg,
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload Formal Doctor Portrait',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Select a clear headshot from your gallery or take a photo with your camera.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primary,
                  ),
                ),
                title: const Text(
                  'Choose from Gallery',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Select JPEG, PNG or WEBP from your device'),
                onTap: () async {
                  Navigator.pop(sheetCtx);
                  try {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(
                      source: ImageSource.gallery,
                      maxWidth: 1024,
                      maxHeight: 1024,
                      imageQuality: 85,
                    );
                    if (picked != null) {
                      final bytes = await picked.readAsBytes();
                      onRealPhotoPicked?.call(bytes, picked.name);
                    }
                  } catch (e) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Could not select photo: $e'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E7FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: Color(0xFF4F46E5),
                  ),
                ),
                title: const Text(
                  'Take a Photo',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Capture a formal portrait with camera'),
                onTap: () async {
                  Navigator.pop(sheetCtx);
                  try {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(
                      source: ImageSource.camera,
                      maxWidth: 1024,
                      maxHeight: 1024,
                      imageQuality: 85,
                    );
                    if (picked != null) {
                      final bytes = await picked.readAsBytes();
                      onRealPhotoPicked?.call(bytes, picked.name);
                    }
                  } catch (e) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Could not open camera: $e'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDemoPhotoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        title: const Text(
          'Demo Profile Photo',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 220,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: demoAvatars.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = demoAvatars[index];
              final isChosen = selectedPhotoPath == item['path'];
              return ListTile(
                leading: CircleAvatar(
                  radius: 20,
                  backgroundImage: AssetImage(item['path']!),
                ),
                title: Text(
                  item['label']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  item['role']!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: isChosen
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primary,
                        size: 20,
                      )
                    : const Icon(Icons.chevron_right_rounded, size: 18),
                onTap: () {
                  Navigator.pop(dialogCtx);
                  onPhotoSelected(item);
                },
              );
            },
          ),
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

  Widget _buildPreviewImage() {
    if (selectedPhotoBytes != null && selectedPhotoBytes!.isNotEmpty) {
      return Image.memory(
        selectedPhotoBytes!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.person, color: AppColors.primary),
      );
    }
    if (selectedPhotoPath != null && selectedPhotoPath!.startsWith('http')) {
      return Image.network(
        selectedPhotoPath!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.person, color: AppColors.primary),
      );
    }
    if (selectedPhotoPath != null && selectedPhotoPath!.isNotEmpty) {
      return Image.asset(
        selectedPhotoPath!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.person, color: AppColors.primary),
      );
    }
    return const Icon(
      Icons.person_outline_rounded,
      size: 30,
      color: AppColors.primary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = (selectedPhotoBytes != null && selectedPhotoBytes!.isNotEmpty) ||
        (selectedPhotoPath != null && selectedPhotoPath!.isNotEmpty);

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
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          'Upload a formal, clear medical headshot for your verified doctor profile',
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
              GestureDetector(
                onTap: () => _handlePickPhoto(context),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasPhoto
                            ? Colors.white
                            : AppColors.primaryContainer,
                        border: Border.all(
                          color: AppColors.primary,
                          width: 2.0,
                        ),
                      ),
                      child: ClipOval(child: _buildPreviewImage()),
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
                      hasPhoto
                          ? (selectedPhotoLabel ?? 'Doctor Portrait Selected')
                          : 'No photo uploaded yet',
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
                          ? 'Ready for BMDC profile review'
                          : 'Upload clear JPEG or PNG photo',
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
                        onPressed: () => _handlePickPhoto(context),
                        icon: Icon(
                          hasPhoto
                              ? Icons.sync_rounded
                              : Icons.add_photo_alternate_outlined,
                          size: 14,
                        ),
                        label: Text(
                          hasPhoto ? 'Change Photo' : 'Upload Photo',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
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
              const Icon(
                Icons.error_outline_rounded,
                size: 14,
                color: AppColors.error,
              ),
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
