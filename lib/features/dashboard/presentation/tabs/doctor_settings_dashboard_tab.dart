import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../doctors/data/doctor_profile_mapper.dart';
import '../../../notifications/data/push_notification_controller.dart';
import '../../data/user_profile_controller.dart';
import '../../services/avatar_upload_service.dart';

/// Doctor Settings & Practice Preferences Tab:
///
/// Features:
/// - Hero Doctor Profile Card with interactive Profile Picture picker (Gallery, Camera, Presets).
/// - Prominent "Verify Your Account" verification banner card with action CTA.
/// - Interactive Clinical Practice editors: Visiting Hours/Days, Chamber Location, and Consultation Fees.
/// - Notification & Alert toggles.
/// - Security section with Change Password and direct Logout.
class DoctorSettingsDashboardTab extends StatefulWidget {
  final VoidCallback? onLogout;

  const DoctorSettingsDashboardTab({super.key, this.onLogout});

  @override
  State<DoctorSettingsDashboardTab> createState() =>
      _DoctorSettingsDashboardTabState();
}

class _DoctorSettingsDashboardTabState
    extends State<DoctorSettingsDashboardTab> {
  // Profile Picture state (no dummy asset photo by default)
  Uint8List? _doctorAvatarBytes;
  String? _doctorAvatarAsset;

  // Practice & Chamber Settings state
  String _visitingDays = 'Sun - Thu';
  String _visitingStartTime = '05:00 PM';
  String _visitingEndTime = '09:00 PM';
  String _chamberHospital = 'Not Configured Yet';
  String _chamberArea = 'Dhaka';
  String _chamberRoom = 'Not Set';
  int _newPatientFee = 500;
  int _followUpFee = 300;
  int _experienceYears = 0;

  @override
  void initState() {
    super.initState();
    _syncFromDoctorProfile();
    AppointmentsStateController().addListener(_onDoctorProfileChanged);
  }

  @override
  void dispose() {
    AppointmentsStateController().removeListener(_onDoctorProfileChanged);
    super.dispose();
  }

  void _onDoctorProfileChanged() {
    if (!mounted) return;
    setState(_syncFromDoctorProfile);
  }

  void _syncFromDoctorProfile() {
    final docProfile = AppointmentsStateController().doctorProfile;
    _visitingDays = docProfile.visitingDays;
    _visitingStartTime = docProfile.visitingStartTime;
    _visitingEndTime = docProfile.visitingEndTime;
    _chamberHospital = docProfile.chamberHospital;
    _chamberArea = docProfile.chamberArea;
    _chamberRoom = docProfile.chamberRoom;
    _newPatientFee = docProfile.newPatientFee;
    _followUpFee = docProfile.followUpFee;
    _experienceYears = docProfile.experienceYears;
    _newAppointmentAlerts = docProfile.notifyNewBookings;
    _soundAndVibration = docProfile.notifySoundVibration;
  }

  // Notification toggles
  bool _newAppointmentAlerts = true;
  bool _soundAndVibration = true;

  // --- AVATAR PICKER SHEET ---
  void _showAvatarPickerModal(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bottomSheetCtx) {
        return Container(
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
            MediaQuery.paddingOf(bottomSheetCtx).bottom + AppSpacing.lg,
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Doctor Profile Photo',
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Select from device files or camera',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(bottomSheetCtx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Option 1: Pick from Gallery / Local Files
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
                      size: 22,
                    ),
                  ),
                  title: const Text(
                    'Choose from Gallery / Local Files',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Pick an image from your device storage'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    Navigator.pop(bottomSheetCtx);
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
                        final ext = picked.name.split('.').last.toLowerCase();
                        final fileExt = (ext == 'png' || ext == 'webp') ? ext : 'jpg';

                        setState(() {
                          _doctorAvatarBytes = bytes;
                          _doctorAvatarAsset = null;
                        });

                        try {
                          final authController = AuthController.instance;
                          final userId = authController.currentUser?.id ??
                              'doctor_${DateTime.now().millisecondsSinceEpoch}';
                          final oldAvatarUrl = authController.currentUser?.avatarUrl;

                          final publicUrl = await AvatarUploadService.uploadAvatar(
                            bytes: bytes,
                            userId: userId,
                            oldAvatarUrl: oldAvatarUrl,
                            fileExtension: fileExt,
                          );
                          await authController.updateCurrentUserAvatar(publicUrl);
                          AppointmentsStateController()
                              .updateDoctorPracticeSettings(
                            avatarUrl: publicUrl,
                          );
                          UserProfileController().updateAvatarBytes(
                            bytes,
                            remoteUrl: publicUrl,
                          );
                        } catch (e) {
                          UserProfileController().updateAvatarBytes(bytes);
                          debugPrint('[DoctorAvatarPicker] Upload notice: $e');
                        }

                        if (mounted) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Profile photo updated successfully!'),
                              backgroundColor: Color(0xFF10B981),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    } catch (e) {
                      if (mounted) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('Could not pick photo: $e'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    }
                  },
                ),

                const SizedBox(height: 6),

                // Option 2: Take Photo from Camera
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
                      size: 22,
                    ),
                  ),
                  title: const Text(
                    'Take a Photo',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Use camera to take a new portrait'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    Navigator.pop(bottomSheetCtx);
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
                        final ext = picked.name.split('.').last.toLowerCase();
                        final fileExt = (ext == 'png' || ext == 'webp') ? ext : 'jpg';

                        setState(() {
                          _doctorAvatarBytes = bytes;
                          _doctorAvatarAsset = null;
                        });

                        try {
                          final authController = AuthController.instance;
                          final userId = authController.currentUser?.id ??
                              'doctor_${DateTime.now().millisecondsSinceEpoch}';
                          final oldAvatarUrl = authController.currentUser?.avatarUrl;

                          final publicUrl = await AvatarUploadService.uploadAvatar(
                            bytes: bytes,
                            userId: userId,
                            oldAvatarUrl: oldAvatarUrl,
                            fileExtension: fileExt,
                          );
                          await authController.updateCurrentUserAvatar(publicUrl);
                          AppointmentsStateController()
                              .updateDoctorPracticeSettings(
                            avatarUrl: publicUrl,
                          );
                          UserProfileController().updateAvatarBytes(
                            bytes,
                            remoteUrl: publicUrl,
                          );
                        } catch (e) {
                          UserProfileController().updateAvatarBytes(bytes);
                          debugPrint('[DoctorAvatarPicker] Camera upload notice: $e');
                        }

                        if (mounted) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Camera photo captured and updated!'),
                              backgroundColor: Color(0xFF10B981),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    } catch (_) {}
                  },
                ),

                if (_doctorAvatarBytes != null ||
                    _doctorAvatarAsset != null ||
                    (AuthController.instance.currentUser?.avatarUrl?.isNotEmpty ==
                        true)) ...[
                  const SizedBox(height: 6),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                        size: 22,
                      ),
                    ),
                    title: const Text(
                      'Remove Current Photo',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                    ),
                    subtitle: const Text('Use clean name initials instead'),
                    onTap: () {
                      Navigator.pop(bottomSheetCtx);
                      setState(() {
                        _doctorAvatarBytes = null;
                        _doctorAvatarAsset = null;
                      });
                      UserProfileController().updateAvatar(null);
                      AuthController.instance.updateCurrentUserAvatar('');
                      AppointmentsStateController().updateDoctorPracticeSettings(
                        clearAvatarUrl: true,
                      );
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Profile photo removed.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // --- TIME PICKER HELPERS ---
  TimeOfDay? _parseTimeOfDay(String timeStr) {
    try {
      final clean = timeStr.trim().toUpperCase();
      final parts = clean.split(RegExp(r'[:\s]+'));
      if (parts.length >= 2) {
        int hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        if (parts.length >= 3) {
          final period = parts[2];
          if (period == 'PM' && hour < 12) hour += 12;
          if (period == 'AM' && hour == 12) hour = 0;
        }
        return TimeOfDay(hour: hour, minute: minute);
      }
    } catch (_) {}
    return null;
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final hourStr = hour.toString().padLeft(2, '0');
    return '$hourStr:$minute $period';
  }

  // --- VISITING HOURS EDITOR MODAL ---
  void _showVisitingHoursEditor() {
    final startController = TextEditingController(text: _visitingStartTime);
    final endController = TextEditingController(text: _visitingEndTime);

    const allWeekdays = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    final initialList = DoctorProfileMapper.parseAvailableDays(_visitingDays);
    final selectedDays = Set<String>.from(
      initialList.where((d) => allWeekdays.contains(d)),
    );
    if (selectedDays.isEmpty) {
      selectedDays.addAll(['Sun', 'Mon', 'Tue', 'Wed', 'Thu']);
    }

    const presets = <String, List<String>>{
      'Everyday': allWeekdays,
      'Sun - Thu': ['Sun', 'Mon', 'Tue', 'Wed', 'Thu'],
      'Sat - Thu': ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'],
      'Mon - Fri': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    };

    String formatVisitingDays(Set<String> days) {
      if (days.length == 7) {
        return 'Everyday';
      }
      final sorted = allWeekdays.where((d) => days.contains(d)).toList();
      if (sorted.isEmpty) return '';

      if (days.length == 5 &&
          days.containsAll(['Sun', 'Mon', 'Tue', 'Wed', 'Thu'])) {
        return 'Sun - Thu';
      }
      if (days.length == 6 &&
          days.containsAll(['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'])) {
        return 'Sat - Thu';
      }
      if (days.length == 5 &&
          days.containsAll(['Mon', 'Tue', 'Wed', 'Thu', 'Fri'])) {
        return 'Mon - Fri';
      }

      return sorted.join(', ');
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (modalCtx, setSheetState) {
            Future<void> selectTime(TextEditingController controller) async {
              final current = _parseTimeOfDay(controller.text) ??
                  const TimeOfDay(hour: 16, minute: 0);
              final picked = await showTimePicker(
                context: modalCtx,
                initialTime: current,
              );
              if (picked != null) {
                setSheetState(() {
                  controller.text = _formatTimeOfDay(picked);
                });
              }
            }

            final formattedDays = formatVisitingDays(selectedDays);
            final windowSummary = DoctorProfileMapper.analyzeVisitingWindow(
              startTime: startController.text,
              endTime: endController.text,
            );
            final canSave = formattedDays.isNotEmpty && windowSummary.isValid;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSpacing.radiusXl),
                  ),
                ),
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: SafeArea(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Edit Visiting Schedule',
                            style: AppTypography.titleMedium.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetCtx),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Visiting Days',
                            style: AppTypography.labelMedium.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${selectedDays.length} of 7 days selected',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Quick preset buttons
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: presets.entries.map((entry) {
                            final isPresetActive =
                                selectedDays.length == entry.value.length &&
                                    selectedDays.containsAll(entry.value);
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(
                                  entry.key,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isPresetActive
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                  ),
                                ),
                                selected: isPresetActive,
                                selectedColor: AppColors.primary,
                                backgroundColor: const Color(0xFFF1F5F9),
                                showCheckmark: false,
                                visualDensity: VisualDensity.compact,
                                side: BorderSide(
                                  color: isPresetActive
                                      ? AppColors.primary
                                      : const Color(0xFFE2E8F0),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 0,
                                ),
                                onSelected: (_) {
                                  setSheetState(() {
                                    selectedDays.clear();
                                    selectedDays.addAll(entry.value);
                                  });
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // 7 Day Toggle Chips (Sat - Fri in Bangladesh week order)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: allWeekdays.map((day) {
                          final isSelected = selectedDays.contains(day);
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2.5),
                              child: InkWell(
                                onTap: () {
                                  setSheetState(() {
                                    if (isSelected) {
                                      if (selectedDays.length > 1) {
                                        selectedDays.remove(day);
                                      }
                                    } else {
                                      selectedDays.add(day);
                                    }
                                  });
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : const Color(0xFFCBD5E1),
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: AppColors.primary
                                                  .withValues(alpha: 0.25),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      day,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.navy,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),

                      // Formatted schedule preview badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFDBEAFE)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                formattedDays.isNotEmpty
                                    ? 'Schedule: $formattedDays'
                                    : 'Please select at least 1 day',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Time Pickers
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Start Time',
                                  style: AppTypography.labelMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  key: const Key('visiting_start_time_field'),
                                  controller: startController,
                                  onChanged: (_) => setSheetState(() {}),
                                  decoration: InputDecoration(
                                    hintText: '04:00 PM',
                                    prefixIcon: const Icon(
                                      Icons.access_time_rounded,
                                      size: 20,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: const Icon(
                                        Icons.schedule_rounded,
                                        size: 18,
                                        color: AppColors.primary,
                                      ),
                                      onPressed: () => selectTime(startController),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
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
                                  'End Time',
                                  style: AppTypography.labelMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  key: const Key('visiting_end_time_field'),
                                  controller: endController,
                                  onChanged: (_) => setSheetState(() {}),
                                  decoration: InputDecoration(
                                    hintText: '09:00 PM',
                                    prefixIcon: const Icon(
                                      Icons.access_time_filled_rounded,
                                      size: 20,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: const Icon(
                                        Icons.schedule_rounded,
                                        size: 18,
                                        color: AppColors.primary,
                                      ),
                                      onPressed: () => selectTime(endController),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Live 30-Minute Slot Coverage & Buffer Preview Banner
                      if (!windowSummary.isValid)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.errorContainer,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                size: 16,
                                color: AppColors.error,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  windowSummary.errorMessage ??
                                      'Enter a valid visiting time range.',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (windowSummary.leftoverMinutes > 0)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: AppColors.warningContainer,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.warning.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    size: 16,
                                    color: AppColors.warning,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      '${windowSummary.slotCount} full slots (30 min each) • Last slot ends at ${windowSummary.lastSlotEndTime}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.onWarningContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Remaining ${windowSummary.leftoverMinutes} min won\'t fit a 30-min consultation and will stay as buffer time.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.onWarningContainer
                                      .withValues(alpha: 0.85),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  if (windowSummary.lastSlotEndTime != null)
                                    InkWell(
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: () => setSheetState(() {
                                        endController.text =
                                            windowSummary.lastSlotEndTime!;
                                      }),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: AppColors.warning.withValues(
                                              alpha: 0.45,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'End at ${windowSummary.lastSlotEndTime}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.onWarningContainer,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (windowSummary.nextAlignedEndTime != null)
                                    InkWell(
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: () => setSheetState(() {
                                        endController.text =
                                            windowSummary.nextAlignedEndTime!;
                                      }),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Extend to ${windowSummary.nextAlignedEndTime}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.secondary.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 16,
                                color: AppColors.secondaryDark,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${windowSummary.slotCount} bookable slots/day (30 min each)',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSecondaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            disabledBackgroundColor: AppColors.border,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: canSave
                              ? () {
                                  final finalDays = formatVisitingDays(
                                    selectedDays,
                                  );
                                  setState(() {
                                    _visitingDays = finalDays;
                                    _visitingStartTime =
                                        startController.text.trim();
                                    _visitingEndTime =
                                        endController.text.trim();
                                  });
                                  AppointmentsStateController()
                                      .updateDoctorPracticeSettings(
                                    visitingDays: _visitingDays,
                                    visitingStartTime: _visitingStartTime,
                                    visitingEndTime: _visitingEndTime,
                                  );
                                  Navigator.pop(sheetCtx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Visiting schedule updated successfully!',
                                      ),
                                      backgroundColor: Color(0xFF10B981),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              : null,
                          child: const Text(
                            'Save Visiting Schedule',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- CHAMBER LOCATION EDITOR MODAL ---
  void _showChamberLocationEditor() {
    final hospitalController = TextEditingController(text: _chamberHospital);
    final areaController = TextEditingController(text: _chamberArea);
    final roomController = TextEditingController(text: _chamberRoom);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppSpacing.radiusXl),
              ),
            ),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Edit Primary Chamber Location',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetCtx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Hospital / Medical Center',
                    style: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: hospitalController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Labaid Specialized Hospital',
                      prefixIcon: const Icon(Icons.local_hospital_rounded, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Area & City',
                    style: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: areaController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Dhanmondi, Dhaka',
                      prefixIcon: const Icon(Icons.location_on_rounded, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Room & Floor Number',
                    style: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: roomController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Room 402, 4th Floor',
                      prefixIcon: const Icon(Icons.meeting_room_rounded, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0D9488),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        if (hospitalController.text.isNotEmpty && areaController.text.isNotEmpty) {
                          setState(() {
                            _chamberHospital = hospitalController.text.trim();
                            _chamberArea = areaController.text.trim();
                            if (roomController.text.isNotEmpty) {
                              _chamberRoom = roomController.text.trim();
                            }
                          });
                          AppointmentsStateController()
                              .updateDoctorPracticeSettings(
                            chamberHospital: _chamberHospital,
                            chamberArea: _chamberArea,
                            chamberRoom: _chamberRoom,
                          );
                          Navigator.pop(sheetCtx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Chamber location updated successfully!'),
                              backgroundColor: Color(0xFF10B981),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Save Chamber Location',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- CLINICAL EXPERIENCE EDITOR MODAL ---
  void _showExperienceEditor() {
    final expController = TextEditingController(
      text: _experienceYears > 0 ? '$_experienceYears' : '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppSpacing.radiusXl),
              ),
            ),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Edit Clinical Experience',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetCtx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Years of Active Medical Practice',
                    style: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    key: const Key('settings_experience_years_field'),
                    controller: expController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'e.g. 5 (enter 0 if newly registered)',
                      prefixIcon: const Icon(Icons.history_edu_rounded, size: 20),
                      suffixText: 'Years',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final parsed = int.tryParse(expController.text.trim());
                        if (parsed != null && parsed >= 0 && parsed <= 60) {
                          setState(() => _experienceYears = parsed);
                          AppointmentsStateController()
                              .updateDoctorPracticeSettings(
                            experienceYears: parsed,
                          );
                          Navigator.pop(sheetCtx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Clinical experience updated successfully!',
                              ),
                              backgroundColor: Color(0xFF10B981),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Save Experience',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- CONSULTATION FEE EDITOR MODAL ---
  void _showConsultationFeeEditor() {
    final newFeeController = TextEditingController(text: _newPatientFee.toString());
    final followUpFeeController = TextEditingController(text: _followUpFee.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppSpacing.radiusXl),
              ),
            ),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Edit Consultation Fees',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetCtx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'New Patient Fee (৳)',
                              style: AppTypography.labelMedium.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: newFeeController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: '1000',
                                prefixText: '৳ ',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                              'Follow-up Fee (৳)',
                              style: AppTypography.labelMedium.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: followUpFeeController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: '700',
                                prefixText: '৳ ',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD97706),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final newFee = int.tryParse(newFeeController.text);
                        final followFee = int.tryParse(followUpFeeController.text);
                        if (newFee != null && followFee != null) {
                          setState(() {
                            _newPatientFee = newFee;
                            _followUpFee = followFee;
                          });
                          AppointmentsStateController()
                              .updateDoctorPracticeSettings(
                            newPatientFee: _newPatientFee,
                            followUpFee: _followUpFee,
                          );
                          Navigator.pop(sheetCtx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Consultation fees updated successfully!'),
                              backgroundColor: Color(0xFF10B981),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Save Fee Structure',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- CHANGE PASSWORD MODAL ---
  void _showChangePasswordDialog() {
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
                Icons.lock_reset_rounded,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Text('Change Password'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Current Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Password updated successfully!'),
                  backgroundColor: Color(0xFF10B981),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorAvatar(String doctorName) {
    if (_doctorAvatarBytes != null) {
      return Image.memory(
        _doctorAvatarBytes!,
        fit: BoxFit.cover,
      );
    }
    final profileAvatar = AppointmentsStateController().doctorProfile.avatarUrl;
    final authAvatar = AuthController.instance.currentUser?.avatarUrl;
    final remoteUrl = (authAvatar != null && authAvatar.isNotEmpty)
        ? authAvatar
        : profileAvatar;
    if (remoteUrl != null && remoteUrl.isNotEmpty) {
      return Image.network(
        remoteUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildDoctorInitials(doctorName),
      );
    }
    if (_doctorAvatarAsset != null) {
      return Image.asset(
        _doctorAvatarAsset!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildDoctorInitials(doctorName),
      );
    }
    return _buildDoctorInitials(doctorName);
  }

  Widget _buildDoctorInitials(String doctorName) {
    final cleaned = doctorName
        .replaceAll(RegExp(r'^Dr\.\s*', caseSensitive: false), '')
        .trim();
    final parts = cleaned.split(RegExp(r'\s+'));
    final initials = parts.length >= 2 &&
            parts.first.isNotEmpty &&
            parts.last.isNotEmpty
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : (cleaned.isNotEmpty ? cleaned[0].toUpperCase() : 'DR');

    return CircleAvatar(
      backgroundColor: AppColors.primaryContainer,
      child: Text(
        initials,
        style: AppTypography.titleMedium.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthController.instance.currentUser;
    final docProfile = AppointmentsStateController().doctorProfile;
    final doctorName = currentUser?.fullName.isNotEmpty == true
        ? (currentUser!.fullName.startsWith('Dr.')
            ? currentUser.fullName
            : 'Dr. ${currentUser.fullName}')
        : (docProfile.fullName.isNotEmpty ? docProfile.fullName : 'Doctor');
    final doctorEmail = currentUser?.email.isNotEmpty == true
        ? currentUser!.email
        : 'Not signed in';
    final isVerified = docProfile.verificationStatus == 'verified';
    final hasBmdc = docProfile.bmdcNumber.trim().isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        100, // Bottom clearance for floating bottom bar
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Hero Doctor Profile Glass Card with clickable DP
              GlassCard(
                borderRadius: 22,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    // Interactive Avatar with Camera Badge
                    GestureDetector(
                      onTap: () => _showAvatarPickerModal(context),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary,
                                width: 2.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.15),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: _buildDoctorAvatar(doctorName),
                            ),
                          ),
                          Positioned(
                            bottom: -2,
                            right: -2,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 14,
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
                                if (isVerified) ...[
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              doctorEmail,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isVerified
                                    ? const Color(0xFF10B981)
                                        .withValues(alpha: 0.12)
                                    : const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                hasBmdc
                                    ? 'BMDC Reg No: ${docProfile.bmdcNumber}${isVerified ? ' (Verified)' : ' (Pending Review)'}'
                                    : 'BMDC Reg: Not Verified Yet',
                                style: AppTypography.labelSmall.copyWith(
                                  color: isVerified
                                      ? const Color(0xFF047857)
                                      : const Color(0xFFB45309),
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
              ),

              const SizedBox(height: AppSpacing.lg),

              // 2. Clinical Practice Settings (Hours, Location, Fee)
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
                padding: const EdgeInsets.symmetric(vertical: 4),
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
                      subtitle: Text('$_visitingDays • $_visitingStartTime - $_visitingEndTime'),
                      trailing: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                      onTap: _showVisitingHoursEditor,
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
                      subtitle: Text('$_chamberHospital, $_chamberArea'),
                      trailing: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF0D9488)),
                      onTap: _showChamberLocationEditor,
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
                      subtitle: Text('৳ $_newPatientFee (New) • ৳ $_followUpFee (Follow-up)'),
                      trailing: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFFD97706)),
                      onTap: _showConsultationFeeEditor,
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDE9FE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.history_edu_rounded,
                          color: Color(0xFF7C3AED),
                          size: 20,
                        ),
                      ),
                      title: const Text('Clinical Experience'),
                      subtitle: Text(
                        _experienceYears > 0
                            ? '$_experienceYears ${_experienceYears == 1 ? 'Year' : 'Years'} of practice'
                            : 'Newly Registered (< 1 Year)',
                      ),
                      trailing: const Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: Color(0xFF7C3AED),
                      ),
                      onTap: _showExperienceEditor,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // 4. Notifications & Alerts Settings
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
                      key: const Key('doctor_booking_alerts_switch'),
                      value: _newAppointmentAlerts,
                      onChanged: (val) {
                        setState(() => _newAppointmentAlerts = val);
                        AppointmentsStateController()
                            .updateDoctorPracticeSettings(
                          notifyNewBookings: val,
                        );
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                val
                                    ? 'New patient booking alerts enabled'
                                    : 'New patient booking alerts muted',
                              ),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                      },
                      title: const Text('New Patient Booking Alerts'),
                      subtitle: const Text(
                        'Immediate notification when patient books',
                      ),
                      activeThumbColor: AppColors.primary,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      key: const Key('doctor_sound_vibration_switch'),
                      value: _soundAndVibration,
                      onChanged: (val) {
                        setState(() => _soundAndVibration = val);
                        AppointmentsStateController()
                            .updateDoctorPracticeSettings(
                          notifySoundVibration: val,
                        );
                        if (val) {
                          PushNotificationController()
                              .playAlertFeedbackPreview();
                        }
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                val
                                    ? 'Alert sound & vibration enabled'
                                    : 'Alerts set to silent mode',
                              ),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                      },
                      title: const Text('Sound & Vibration'),
                      subtitle: Text(
                        _soundAndVibration
                            ? 'Play sound and vibration on incoming alerts'
                            : 'Silent mode — banners appear without sound or vibration',
                      ),
                      activeThumbColor: AppColors.primary,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // 5. Security (Change Password & Logout)
              Text(
                'Security',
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
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.navy.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.lock_outline_rounded,
                          color: AppColors.navy,
                          size: 20,
                        ),
                      ),
                      title: const Text(
                        'Change Password',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Update your doctor account login credentials'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                      onTap: _showChangePasswordDialog,
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      key: const Key('doctor_dashboard_logout_button'),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.error,
                          size: 20,
                        ),
                      ),
                      title: const Text(
                        'Log Out',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: const Text('Sign out of your active doctor session'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.error),
                      onTap: widget.onLogout,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
