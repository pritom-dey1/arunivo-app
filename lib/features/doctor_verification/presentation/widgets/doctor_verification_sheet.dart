import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../dashboard/data/user_profile_controller.dart';
import '../../../dashboard/services/avatar_upload_service.dart';
import '../../data/doctor_verification_upload_service.dart';
import 'consultation_mode_selector.dart';
import 'document_selection_card.dart';
import 'qualification_selector.dart';
import 'verification_photo_picker.dart';
import 'verification_review_summary.dart';
import 'verification_step_indicator.dart';

/// Doctor Verification Onboarding Modal Bottom Sheet.
///
/// Features:
/// - 3-step structured wizard: Professional Details -> Documents -> Practice & Review.
/// - Supports [isMandatory] mode where the modal cannot be closed, dragged away,
///   or skipped until verification is submitted to Supabase (`public.doctor_profiles`).
/// - Uploads real portrait & certificate scans to Supabase Storage in live mode.
class DoctorVerificationSheet extends StatefulWidget {
  final bool isMandatory;

  const DoctorVerificationSheet({
    super.key,
    this.isMandatory = false,
  });

  static Future<bool?> show(
    BuildContext context, {
    bool isMandatory = false,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: !isMandatory,
      enableDrag: !isMandatory,
      backgroundColor: Colors.transparent,
      builder: (context) => DoctorVerificationSheet(isMandatory: isMandatory),
    );
  }

  @override
  State<DoctorVerificationSheet> createState() =>
      _DoctorVerificationSheetState();
}

class _DoctorVerificationSheetState extends State<DoctorVerificationSheet> {
  int _currentStep = 0;
  bool _isSubmitting = false;

  // --- STEP 1: Professional Details ---
  final _legalNameController = TextEditingController(text: 'Dr. Priya Dey');
  final _bmdcController = TextEditingController(text: 'A-87291');
  final _institutionController =
      TextEditingController(text: 'Dhaka Medical College');
  final _experienceYearsController = TextEditingController(text: '5');
  final _specialtyController = TextEditingController(text: 'Cardiology');

  String? _selectedPhotoPath = 'assets/images/doctor_tanvir.jpg';
  Uint8List? _selectedPhotoBytes;
  String? _selectedPhotoFileName;
  String? _selectedPhotoLabel = 'Dr. Priya Dey';
  String? _selectedQualification = 'MBBS';

  // Errors for Step 1
  String? _legalNameError;
  String? _photoError;
  String? _qualificationError;
  String? _bmdcError;
  String? _institutionError;
  String? _experienceError;

  // --- STEP 2: Documents ---
  String? _bmdcCertDoc = 'bmdc_registration_certificate_official.pdf';
  Uint8List? _bmdcCertBytes;
  String? _primaryDegreeDoc = 'primary_degree_convocation_cert.pdf';
  Uint8List? _primaryDegreeBytes;
  String? _specialtyDoc = 'fcps_specialty_qualification_proof.pdf';
  Uint8List? _specialtyDocBytes;

  // Errors for Step 2
  String? _bmdcCertError;
  String? _primaryDegreeError;
  String? _specialtyDocError;

  // --- STEP 3: Practice & Review ---
  final _workplaceController =
      TextEditingController(text: 'Labaid Specialized Hospital');
  String? _selectedConsultationMode = 'Online Video Consultation';
  bool _declarationAccepted = false;

  // Errors for Step 3
  String? _consultationModeError;
  String? _declarationError;

  // Tracks whether the user has interacted with the form
  bool _hasChanges = false;

  bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    if (!_isTestEnv) {
      final user = AuthController.instance.currentUser;
      final docProfile = AppointmentsStateController().doctorProfile;

      final realName = (user != null && user.fullName.trim().isNotEmpty)
          ? (user.fullName.trim().startsWith('Dr.')
              ? user.fullName.trim()
              : 'Dr. ${user.fullName.trim()}')
          : (docProfile.fullName != 'Doctor' ? docProfile.fullName : '');

      _legalNameController.text = realName;
      _bmdcController.text = docProfile.bmdcNumber;
      _institutionController.text = docProfile.medicalInstitution;
      _experienceYearsController.text = docProfile.experienceYears > 0
          ? '${docProfile.experienceYears}'
          : '';
      _specialtyController.text =
          docProfile.specialty == 'General Medicine' ? '' : docProfile.specialty;
      _workplaceController.text =
          (docProfile.chamberHospital == 'Not Configured Yet' ||
                  docProfile.chamberHospital == 'Pending Chamber Setup')
              ? ''
              : docProfile.chamberHospital;

      // Never pre-fill dummy photos or dummy certificates in live app mode
      final existingAvatar = user?.avatarUrl ?? docProfile.avatarUrl;
      if (existingAvatar != null && existingAvatar.startsWith('http')) {
        _selectedPhotoPath = existingAvatar;
        _selectedPhotoLabel = realName.isNotEmpty ? realName : 'Doctor Portrait';
      } else {
        _selectedPhotoPath = null;
        _selectedPhotoLabel = null;
      }

      _bmdcCertDoc = null;
      _primaryDegreeDoc = null;
      _specialtyDoc = null;
    }

    _legalNameController.addListener(_markChanged);
    _bmdcController.addListener(_markChanged);
    _institutionController.addListener(_markChanged);
    _experienceYearsController.addListener(_markChanged);
    _specialtyController.addListener(_markChanged);
    _workplaceController.addListener(_markChanged);
  }

  void _markChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  @override
  void dispose() {
    _legalNameController.dispose();
    _bmdcController.dispose();
    _institutionController.dispose();
    _experienceYearsController.dispose();
    _specialtyController.dispose();
    _workplaceController.dispose();
    super.dispose();
  }

  // --- VALIDATIONS ---
  bool _validateStep1() {
    var isValid = true;
    setState(() {
      if (_legalNameController.text.trim().isEmpty) {
        _legalNameError =
            'Full legal name is required as per BMDC registration.';
        isValid = false;
      } else {
        _legalNameError = null;
      }

      final hasPhoto =
          (_selectedPhotoBytes != null && _selectedPhotoBytes!.isNotEmpty) ||
              (_selectedPhotoPath != null && _selectedPhotoPath!.isNotEmpty);
      if (!hasPhoto) {
        _photoError = 'Profile photo upload is required.';
        isValid = false;
      } else {
        _photoError = null;
      }

      if (_selectedQualification == null) {
        _qualificationError =
            'Please select your primary qualification (MBBS or BDS).';
        isValid = false;
      } else {
        _qualificationError = null;
      }

      if (_bmdcController.text.trim().isEmpty) {
        _bmdcError = 'BMDC registration number is required.';
        isValid = false;
      } else {
        _bmdcError = null;
      }

      if (_institutionController.text.trim().isEmpty) {
        _institutionError = 'Medical institution / college name is required.';
        isValid = false;
      } else {
        _institutionError = null;
      }

      final rawExp = _experienceYearsController.text.trim();
      final parsedExp = int.tryParse(rawExp);
      if (rawExp.isEmpty || parsedExp == null || parsedExp < 0 || parsedExp > 60) {
        _experienceError =
            'Enter valid clinical experience in years (0 to 60).';
        isValid = false;
      } else {
        _experienceError = null;
      }
    });
    return isValid;
  }

  bool _validateStep2() {
    var isValid = true;
    setState(() {
      if (_bmdcCertDoc == null || _bmdcCertDoc!.trim().isEmpty) {
        _bmdcCertError = 'BMDC registration certificate document is required.';
        isValid = false;
      } else {
        _bmdcCertError = null;
      }

      if (_primaryDegreeDoc == null || _primaryDegreeDoc!.trim().isEmpty) {
        _primaryDegreeError = 'Primary degree certificate document is required.';
        isValid = false;
      } else {
        _primaryDegreeError = null;
      }

      // Specialty proof is required only if a specialty was claimed in Step 1
      final hasSpecialty = _specialtyController.text.trim().isNotEmpty;
      if (hasSpecialty &&
          (_specialtyDoc == null || _specialtyDoc!.trim().isEmpty)) {
        _specialtyDocError =
            'Specialty proof is required when claiming a specialty.';
        isValid = false;
      } else {
        _specialtyDocError = null;
      }
    });
    return isValid;
  }

  bool _validateStep3() {
    var isValid = true;
    setState(() {
      if (_selectedConsultationMode == null) {
        _consultationModeError = 'Please select a consultation mode.';
        isValid = false;
      } else {
        _consultationModeError = null;
      }

      if (!_declarationAccepted) {
        _declarationError =
            'You must confirm the accuracy of your credentials to proceed.';
        isValid = false;
      } else {
        _declarationError = null;
      }
    });
    return isValid;
  }

  void _handleContinue() {
    if (_currentStep == 0) {
      if (_validateStep1()) {
        setState(() => _currentStep = 1);
      }
    } else if (_currentStep == 1) {
      if (_validateStep2()) {
        setState(() => _currentStep = 2);
      }
    }
  }

  void _handleBack() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    }
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;

    // Full validation
    final step1Valid = _validateStep1();
    final step2Valid = _validateStep2();
    final step3Valid = _validateStep3();

    if (!step1Valid) {
      setState(() => _currentStep = 0);
      return;
    }
    if (!step2Valid) {
      setState(() => _currentStep = 1);
      return;
    }
    if (!step3Valid) {
      return;
    }

    setState(() => _isSubmitting = true);

    String? uploadedAvatarUrl =
        (_selectedPhotoPath != null && _selectedPhotoPath!.startsWith('http'))
            ? _selectedPhotoPath
            : null;
    final submittedDocs = <String>[];

    if (!_isTestEnv) {
      final authCtrl = AuthController.instance;
      final userId = authCtrl.currentUser?.id ??
          AppointmentsStateController().doctorProfile.userId;

      // 1. Upload formal portrait photo if newly selected
      if (_selectedPhotoBytes != null && _selectedPhotoBytes!.isNotEmpty) {
        try {
          final ext = (_selectedPhotoFileName ?? 'jpg').split('.').last;
          final url = await AvatarUploadService.uploadAvatar(
            bytes: _selectedPhotoBytes!,
            userId: userId,
            oldAvatarUrl: authCtrl.currentUser?.avatarUrl,
            fileExtension: ext,
          );
          uploadedAvatarUrl = url;
          await authCtrl.updateCurrentUserAvatar(url);
          UserProfileController().updateAvatarBytes(
            _selectedPhotoBytes,
            remoteUrl: url,
          );
        } catch (e) {
          debugPrint('[DoctorVerification] Photo upload warning: $e');
          UserProfileController().updateAvatarBytes(_selectedPhotoBytes);
        }
      }

      // 2. Upload verification certificates to Supabase Storage
      Future<void> uploadDocIfNeeded({
        required String label,
        required String? fileName,
        required Uint8List? bytes,
        required String docType,
      }) async {
        if (fileName == null || fileName.trim().isEmpty) return;
        if (bytes != null && bytes.isNotEmpty) {
          try {
            final ext = fileName.contains('.')
                ? fileName.split('.').last
                : 'jpg';
            final url = await DoctorVerificationUploadService
                .uploadVerificationDocument(
              bytes: bytes,
              userId: userId,
              docType: docType,
              fileExtension: ext,
            );
            submittedDocs.add('$label|$url');
            return;
          } catch (e) {
            debugPrint('[DoctorVerification] Doc upload warning ($docType): $e');
          }
        }
        submittedDocs.add('$label: $fileName');
      }

      await uploadDocIfNeeded(
        label: 'BMDC Certificate',
        fileName: _bmdcCertDoc,
        bytes: _bmdcCertBytes,
        docType: 'bmdc_cert',
      );
      await uploadDocIfNeeded(
        label: 'Primary Degree',
        fileName: _primaryDegreeDoc,
        bytes: _primaryDegreeBytes,
        docType: 'primary_degree',
      );
      await uploadDocIfNeeded(
        label: 'Specialty Proof',
        fileName: _specialtyDoc,
        bytes: _specialtyDocBytes,
        docType: 'specialty_proof',
      );

      // 3. Persist full verification record to public.doctor_profiles ('pending')
      final parsedExperienceYears =
          int.tryParse(_experienceYearsController.text.trim()) ?? 0;
      final saved = await AppointmentsStateController().submitDoctorVerification(
        fullName: _legalNameController.text.trim(),
        bmdcNumber: _bmdcController.text.trim(),
        degrees: _selectedQualification ?? 'MBBS',
        medicalInstitution: _institutionController.text.trim(),
        specialty: _specialtyController.text.trim().isNotEmpty
            ? _specialtyController.text.trim()
            : 'General Medicine',
        experienceYears: parsedExperienceYears,
        chamberHospital: _workplaceController.text.trim().isNotEmpty
            ? _workplaceController.text.trim()
            : 'Online Consultation Chamber',
        consultationMode:
            _selectedConsultationMode ?? 'Online Video Consultation',
        verificationDocs: submittedDocs,
        avatarUrl: uploadedAvatarUrl,
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (!saved) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not submit verification to server. Please check your internet connection and try again.',
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      setState(() => _isSubmitting = false);
    }

    // Show Confirmation Dialog
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: Color(0xFF16A34A),
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                _isTestEnv ? 'Submission Preview' : 'Verification Submitted',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isTestEnv
                    ? const Color(0xFFF1F5F9)
                    : const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isTestEnv
                      ? const Color(0xFFE2E8F0)
                      : const Color(0xFFBBF7D0),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isTestEnv
                        ? Icons.info_outline_rounded
                        : Icons.verified_user_outlined,
                    color: _isTestEnv
                        ? AppColors.primary
                        : const Color(0xFF15803D),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _isTestEnv
                          ? 'This is a UI preview. No information or documents have been submitted.'
                          : 'Your BMDC credentials & documents have been sent to Arunivo Administration for verification.',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              _isTestEnv
                  ? 'Your profile details and document placeholders have been validated locally for this demonstration.'
                  : 'Your account status is now "Under Verification". Once approved by an administrator, your profile will automatically appear in the Arunivo Doctor Directory.',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogCtx); // Close dialog
                Navigator.pop(context, true); // Close sheet with success
              },
              child: const Text(
                'Done',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- DISCARD CONFIRMATION DIALOG (non-mandatory only) ---
  Future<bool> _handleCloseRequest() async {
    if (widget.isMandatory) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Verification is mandatory. Please complete and submit your BMDC credentials to continue.',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.navy,
        ),
      );
      return false;
    }

    if (!_hasChanges) return true;

    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        title: const Text('Discard your changes?'),
        content: const Text(
          'You have unsaved information in this verification form. Are you sure you want to exit without finishing?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Keep Editing'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    return discard == true;
  }

  void _onCloseButtonPressed() async {
    final navigator = Navigator.of(context);
    final shouldClose = await _handleCloseRequest();
    if (shouldClose) {
      navigator.pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final docProfile = AppointmentsStateController().doctorProfile;
    final isRejected =
        !_isTestEnv && docProfile.verificationStatus == 'rejected';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final shouldClose = await _handleCloseRequest();
        if (shouldClose) {
          navigator.pop(false);
        }
      },
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 600,
            maxHeight: screenHeight * 0.94,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 25,
                  offset: Offset(0, -6),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Drag Handle (hidden in mandatory mode)
                  if (!widget.isMandatory)
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(top: 10, bottom: 6),
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 14),

                  // 2. Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      4,
                      AppSpacing.sm,
                      4,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (widget.isMandatory) ...[
                                Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryContainer,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.verified_user_rounded,
                                        size: 13,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'REQUIRED FOR DOCTOR ACCESS',
                                        style: AppTypography.labelSmall
                                            .copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 10,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              Text(
                                'Doctor Verification',
                                style: AppTypography.titleLarge.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.isMandatory
                                    ? 'Submit your BMDC credentials to unlock your doctor dashboard.'
                                    : 'Complete your professional profile for review.',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Close button is strictly hidden in mandatory mode so modal cannot be dismissed or skipped
                        if (!widget.isMandatory)
                          IconButton(
                            onPressed: _onCloseButtonPressed,
                            icon: const Icon(Icons.close_rounded),
                            color: AppColors.textSecondary,
                          ),
                      ],
                    ),
                  ),

                  // Optional Rejection Notice if Admin rejected earlier submission
                  if (isRejected)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        6,
                        AppSpacing.lg,
                        4,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.error,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                docProfile.rejectionReason != null &&
                                        docProfile.rejectionReason!
                                            .trim()
                                            .isNotEmpty
                                    ? 'Previous submission rejected: ${docProfile.rejectionReason}. Please update and resubmit.'
                                    : 'Your previous BMDC submission requires correction. Please verify your details and resubmit.',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF991B1B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // 3. Step Progress Indicator
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: VerificationStepIndicator(
                      currentStep: _currentStep,
                      onStepTapped: (step) {
                        if (step < _currentStep) {
                          setState(() => _currentStep = step);
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),
                  const Divider(height: 1),

                  // 4. Scrollable Form Content
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        bottomInset > 0
                            ? bottomInset + AppSpacing.md
                            : AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_currentStep == 0)
                            _buildStep1Professional()
                          else if (_currentStep == 1)
                            _buildStep2Documents()
                          else
                            _buildStep3PracticeAndReview(),
                        ],
                      ),
                    ),
                  ),

                  // 5. Persistent Bottom Action Buttons
                  Container(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: const Border(
                        top: BorderSide(color: Color(0xFFF1F5F9), width: 1.2),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        if (_currentStep > 0) ...[
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.textSecondary,
                                  side: const BorderSide(
                                    color: AppColors.borderLight,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _isSubmitting ? null : _handleBack,
                                child: const Text(
                                  'Back',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                        ],
                        Expanded(
                          flex: _currentStep == 0 ? 1 : 2,
                          child: SizedBox(
                            height: 46,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: _currentStep == 2
                                    ? const Color(0xFF10B981)
                                    : AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _isSubmitting
                                  ? null
                                  : (_currentStep == 2
                                      ? _handleSubmit
                                      : _handleContinue),
                              child: _isSubmitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      _currentStep == 2
                                          ? 'Submit for Review'
                                          : 'Continue',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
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
          ),
        ),
      ),
    );
  }

  // ==========================================
  // STEP 1: PROFESSIONAL DETAILS
  // ==========================================
  Widget _buildStep1Professional() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          controller: _legalNameController,
          label: 'Full Legal Name',
          isRequired: true,
          placeholder: 'e.g. Dr. Full Name',
          helperText: 'Enter your name as it appears on your BMDC registration.',
          icon: Icons.badge_outlined,
          errorText: _legalNameError,
        ),

        const SizedBox(height: AppSpacing.md),

        VerificationPhotoPicker(
          selectedPhotoPath: _selectedPhotoPath,
          selectedPhotoBytes: _selectedPhotoBytes,
          selectedPhotoLabel: _selectedPhotoLabel,
          errorText: _photoError,
          onPhotoSelected: (item) {
            setState(() {
              _selectedPhotoPath = item['path'];
              _selectedPhotoBytes = null;
              _selectedPhotoLabel = item['label'];
              _photoError = null;
              _hasChanges = true;
            });
          },
          onRealPhotoPicked: (bytes, fileName) {
            setState(() {
              _selectedPhotoBytes = bytes;
              _selectedPhotoFileName = fileName;
              _selectedPhotoPath = null;
              _selectedPhotoLabel = fileName;
              _photoError = null;
              _hasChanges = true;
            });
          },
        ),

        const SizedBox(height: AppSpacing.md),

        QualificationSelector(
          selectedQualification: _selectedQualification,
          errorText: _qualificationError,
          onSelected: (val) {
            setState(() {
              _selectedQualification = val;
              _qualificationError = null;
              _hasChanges = true;
            });
          },
        ),

        const SizedBox(height: AppSpacing.md),

        _buildTextField(
          controller: _bmdcController,
          label: 'BMDC Registration Number',
          isRequired: true,
          placeholder: 'e.g. A-87291',
          helperText: 'Letters, digits & separators are allowed (e.g. A-87291).',
          icon: Icons.verified_outlined,
          keyboardType: TextInputType.text,
          errorText: _bmdcError,
        ),

        const SizedBox(height: AppSpacing.md),

        _buildTextField(
          controller: _institutionController,
          label: 'Institution / Medical College',
          isRequired: true,
          placeholder: 'e.g. Dhaka Medical College',
          helperText: 'Name of the medical college from which you graduated.',
          icon: Icons.school_outlined,
          errorText: _institutionError,
        ),

        const SizedBox(height: AppSpacing.md),

        _buildTextField(
          fieldKey: const Key('verification_experience_years_field'),
          controller: _experienceYearsController,
          label: 'Years of Clinical Experience',
          isRequired: true,
          placeholder: 'e.g. 5 (enter 0 if newly registered)',
          helperText: 'Total years of active medical practice shown on your public profile.',
          icon: Icons.history_edu_rounded,
          keyboardType: TextInputType.number,
          errorText: _experienceError,
        ),

        const SizedBox(height: AppSpacing.md),

        _buildTextField(
          controller: _specialtyController,
          label: 'Claimed Specialty',
          isRequired: false,
          placeholder: 'e.g. Cardiology, Medicine, Pediatrics',
          helperText:
              'Add a specialty only if you can provide supporting credentials.',
          icon: Icons.medical_information_outlined,
        ),
      ],
    );
  }

  // ==========================================
  // STEP 2: DOCUMENTS
  // ==========================================
  Widget _buildStep2Documents() {
    final hasSpecialty = _specialtyController.text.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: Color(0xFF1D4ED8),
                size: 20,
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Your documents will be used for professional verification.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E40AF),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        DocumentSelectionCard(
          title: 'BMDC Registration Certificate',
          isRequired: true,
          helperText: 'Current official certificate or smart card from BMDC',
          icon: Icons.verified_user_outlined,
          selectedFileName: _bmdcCertDoc,
          errorText: _bmdcCertError,
          onDocumentSelected: (name) {
            setState(() {
              _bmdcCertDoc = name;
              _bmdcCertError = null;
              _hasChanges = true;
            });
          },
          onRealDocumentPicked: (bytes, name) {
            setState(() {
              _bmdcCertBytes = bytes;
              _bmdcCertDoc = name;
              _bmdcCertError = null;
              _hasChanges = true;
            });
          },
          onDocumentRemoved: () {
            setState(() {
              _bmdcCertDoc = null;
              _bmdcCertBytes = null;
              _hasChanges = true;
            });
          },
        ),

        const SizedBox(height: AppSpacing.md),

        DocumentSelectionCard(
          title: 'Primary Degree Certificate',
          isRequired: true,
          helperText: 'Convocation or provisional certificate of MBBS/BDS',
          icon: Icons.school_outlined,
          selectedFileName: _primaryDegreeDoc,
          errorText: _primaryDegreeError,
          onDocumentSelected: (name) {
            setState(() {
              _primaryDegreeDoc = name;
              _primaryDegreeError = null;
              _hasChanges = true;
            });
          },
          onRealDocumentPicked: (bytes, name) {
            setState(() {
              _primaryDegreeBytes = bytes;
              _primaryDegreeDoc = name;
              _primaryDegreeError = null;
              _hasChanges = true;
            });
          },
          onDocumentRemoved: () {
            setState(() {
              _primaryDegreeDoc = null;
              _primaryDegreeBytes = null;
              _hasChanges = true;
            });
          },
        ),

        const SizedBox(height: AppSpacing.md),

        DocumentSelectionCard(
          title: 'Specialty Qualification Proof',
          isRequired: hasSpecialty,
          helperText: hasSpecialty
              ? 'Required for claimed specialty "${_specialtyController.text.trim()}" (FCPS, MD, MS)'
              : 'Optional post-graduate certification (FCPS, MD, MS, Diploma)',
          icon: Icons.workspace_premium_outlined,
          selectedFileName: _specialtyDoc,
          errorText: _specialtyDocError,
          onDocumentSelected: (name) {
            setState(() {
              _specialtyDoc = name;
              _specialtyDocError = null;
              _hasChanges = true;
            });
          },
          onRealDocumentPicked: (bytes, name) {
            setState(() {
              _specialtyDocBytes = bytes;
              _specialtyDoc = name;
              _specialtyDocError = null;
              _hasChanges = true;
            });
          },
          onDocumentRemoved: () {
            setState(() {
              _specialtyDoc = null;
              _specialtyDocBytes = null;
              _hasChanges = true;
            });
          },
        ),
      ],
    );
  }

  // ==========================================
  // STEP 3: PRACTICE & REVIEW
  // ==========================================
  Widget _buildStep3PracticeAndReview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConsultationModeSelector(
          selectedMode: _selectedConsultationMode,
          errorText: _consultationModeError,
          onSelected: (mode) {
            setState(() {
              _selectedConsultationMode = mode;
              _consultationModeError = null;
              _hasChanges = true;
            });
          },
        ),

        const SizedBox(height: AppSpacing.md),

        _buildTextField(
          controller: _workplaceController,
          label: 'Current Hospital / Workplace',
          isRequired: false,
          placeholder: 'e.g. Dhaka Medical College Hospital',
          helperText: 'Affiliated hospital or medical institution (optional).',
          icon: Icons.local_hospital_outlined,
        ),

        const SizedBox(height: AppSpacing.lg),

        VerificationReviewSummary(
          legalName: _legalNameController.text.trim(),
          photoLabel: _selectedPhotoLabel,
          photoPath: _selectedPhotoPath,
          photoBytes: _selectedPhotoBytes,
          qualification: _selectedQualification ?? 'MBBS',
          bmdcNumber: _bmdcController.text.trim(),
          institution: _institutionController.text.trim(),
          experienceYears:
              int.tryParse(_experienceYearsController.text.trim()) ?? 0,
          specialty: _specialtyController.text.trim(),
          bmdcCertDoc: _bmdcCertDoc,
          primaryDegreeDoc: _primaryDegreeDoc,
          specialtyDoc: _specialtyDoc,
          workplace: _workplaceController.text.trim(),
          consultationMode:
              _selectedConsultationMode ?? 'Online Video Consultation',
          onEditStep: (step) {
            setState(() => _currentStep = step);
          },
        ),

        const SizedBox(height: AppSpacing.lg),

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _declarationError != null
                  ? AppColors.error
                  : AppColors.borderLight,
              width: _declarationError != null ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _declarationAccepted,
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _declarationAccepted = val ?? false;
                        if (_declarationAccepted) _declarationError = null;
                        _hasChanges = true;
                      });
                    },
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _declarationAccepted = !_declarationAccepted;
                          if (_declarationAccepted) _declarationError = null;
                          _hasChanges = true;
                        });
                      },
                      child: const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Text(
                          'I confirm that the information and documents provided are accurate, and I authorize Arunivo to review my professional credentials.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_declarationError != null) ...[
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    _declarationError!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    Key? fieldKey,
    required TextEditingController controller,
    required String label,
    required bool isRequired,
    required String placeholder,
    String? helperText,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            if (isRequired)
              const Text(
                ' *',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          key: fieldKey,
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: placeholder,
            prefixIcon: icon != null
                ? Icon(icon, size: 20, color: AppColors.textSecondary)
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: errorText != null
                    ? AppColors.error
                    : AppColors.borderLight,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: errorText != null ? AppColors.error : AppColors.primary,
                width: 1.8,
              ),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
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
                  errorText,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ] else if (helperText != null) ...[
          const SizedBox(height: 4),
          Text(
            helperText,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  }
}
