import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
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
/// - Presentation-level validation with clear inline error messages.
/// - UI-only mock document and photo selections without device permissions or network calls.
/// - Unsaved changes discard confirmation on close and Android back.
/// - Responsive modal centered and constrained (maxWidth: 600) on larger screens.
class DoctorVerificationSheet extends StatefulWidget {
  const DoctorVerificationSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const DoctorVerificationSheet(),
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
  final _specialtyController = TextEditingController(text: 'Cardiology');

  String? _selectedPhotoPath = 'assets/images/doctor_tanvir.jpg';
  String? _selectedPhotoLabel = 'Dr. Priya Dey';
  String? _selectedQualification = 'MBBS';

  // Errors for Step 1
  String? _legalNameError;
  String? _photoError;
  String? _qualificationError;
  String? _bmdcError;
  String? _institutionError;

  // --- STEP 2: Documents ---
  String? _bmdcCertDoc = 'bmdc_registration_certificate_official.pdf';
  String? _primaryDegreeDoc = 'primary_degree_convocation_cert.pdf';
  String? _specialtyDoc = 'fcps_specialty_qualification_proof.pdf';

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
      _institutionController.text = '';
      _specialtyController.text =
          docProfile.specialty == 'General Medicine' ? '' : docProfile.specialty;
      _workplaceController.text =
          (docProfile.chamberHospital == 'Not Configured Yet' ||
                  docProfile.chamberHospital == 'Pending Chamber Setup')
              ? ''
              : docProfile.chamberHospital;
      _selectedPhotoLabel = realName.isNotEmpty ? realName : 'Doctor Portrait';
    }
    _legalNameController.addListener(_markChanged);
    _bmdcController.addListener(_markChanged);
    _institutionController.addListener(_markChanged);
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
    _specialtyController.dispose();
    _workplaceController.dispose();
    super.dispose();
  }

  // --- VALIDATIONS ---
  bool _validateStep1() {
    var isValid = true;
    setState(() {
      if (_legalNameController.text.trim().isEmpty) {
        _legalNameError = 'Full legal name is required as per BMDC registration.';
        isValid = false;
      } else {
        _legalNameError = null;
      }

      if (_selectedPhotoPath == null) {
        _photoError = 'Profile photo selection is required.';
        isValid = false;
      } else {
        _photoError = null;
      }

      if (_selectedQualification == null) {
        _qualificationError = 'Please select your primary qualification (MBBS or BDS).';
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
    });
    return isValid;
  }

  bool _validateStep2() {
    var isValid = true;
    setState(() {
      if (_bmdcCertDoc == null) {
        _bmdcCertError = 'BMDC registration certificate document is required.';
        isValid = false;
      } else {
        _bmdcCertError = null;
      }

      if (_primaryDegreeDoc == null) {
        _primaryDegreeError = 'Primary degree certificate document is required.';
        isValid = false;
      } else {
        _primaryDegreeError = null;
      }

      // Specialty proof is required only if a specialty was claimed in Step 1
      final hasSpecialty = _specialtyController.text.trim().isNotEmpty;
      if (hasSpecialty && _specialtyDoc == null) {
        _specialtyDocError = 'Specialty proof is required when claiming a specialty.';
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
        _declarationError = 'You must confirm the accuracy of your credentials to proceed.';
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

    // Simulated local demo delay & persist doctor verification submission to Supabase
    await Future<void>.delayed(const Duration(milliseconds: 650));

    AppointmentsStateController().updateDoctorPracticeSettings(
      fullName: _legalNameController.text.trim(),
      bmdcNumber: _bmdcController.text.trim(),
      specialty: _specialtyController.text.trim().isNotEmpty
          ? _specialtyController.text.trim()
          : 'General Medicine',
      degrees: _selectedQualification ?? 'MBBS',
      chamberHospital: _workplaceController.text.trim().isNotEmpty
          ? _workplaceController.text.trim()
          : 'Labaid Specialized Hospital',
      verificationStatus: 'pending',
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    // Show Clearly Labeled Demo Submission Confirmation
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
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: Color(0xFF16A34A),
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text(
                'Submission Preview',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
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
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'This is a UI preview. No information or documents have been submitted.',
                      style: TextStyle(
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
            const Text(
              'Your profile details and document placeholders have been validated locally for this demonstration.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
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
                Navigator.pop(context); // Close sheet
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

  // --- DISCARD CONFIRMATION DIALOG ---
  Future<bool> _handleCloseRequest() async {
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
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final shouldClose = await _handleCloseRequest();
        if (shouldClose) {
          navigator.pop();
        }
      },
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 600,
            maxHeight: screenHeight * 0.92,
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
                  // 1. Drag Handle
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
                  ),

                  // 2. Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 4, AppSpacing.sm, 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Doctor Verification',
                                style: AppTypography.titleLarge.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Complete your professional profile for review.',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _onCloseButtonPressed,
                          icon: const Icon(Icons.close_rounded),
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),

                  // 3. Step Progress Indicator
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: VerificationStepIndicator(
                      currentStep: _currentStep,
                      onStepTapped: (step) {
                        setState(() => _currentStep = step);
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
                        bottomInset > 0 ? bottomInset + AppSpacing.md : AppSpacing.md,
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

                  // 5. Persistent Bottom Action Buttons (never overlapping content)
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
                                  side: const BorderSide(color: AppColors.borderLight),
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
                                  : (_currentStep == 2 ? _handleSubmit : _handleContinue),
                              child: _isSubmitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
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
        // A. Full Legal Name
        _buildTextField(
          controller: _legalNameController,
          label: 'Full Legal Name',
          isRequired: true,
          placeholder: 'Dr. Priya Dey',
          helperText: 'Enter your name as it appears on your BMDC registration.',
          icon: Icons.badge_outlined,
          errorText: _legalNameError,
        ),

        const SizedBox(height: AppSpacing.md),

        // B. Profile Photo Picker
        VerificationPhotoPicker(
          selectedPhotoPath: _selectedPhotoPath,
          selectedPhotoLabel: _selectedPhotoLabel,
          errorText: _photoError,
          onPhotoSelected: (item) {
            setState(() {
              _selectedPhotoPath = item['path'];
              _selectedPhotoLabel = item['label'];
              _photoError = null;
              _hasChanges = true;
            });
          },
        ),

        const SizedBox(height: AppSpacing.md),

        // C. Primary Qualification (MBBS vs BDS)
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

        // D. BMDC Registration Number
        _buildTextField(
          controller: _bmdcController,
          label: 'BMDC Registration Number',
          isRequired: true,
          placeholder: 'Enter your registration number',
          helperText: 'Letters, digits & separators are allowed (e.g. A-87291).',
          icon: Icons.verified_outlined,
          keyboardType: TextInputType.text,
          errorText: _bmdcError,
        ),

        const SizedBox(height: AppSpacing.md),

        // E. Institution / Medical College
        _buildTextField(
          controller: _institutionController,
          label: 'Institution / Medical College',
          isRequired: true,
          placeholder: 'Enter your institution name',
          helperText: 'Name of the medical college from which you graduated.',
          icon: Icons.school_outlined,
          errorText: _institutionError,
        ),

        const SizedBox(height: AppSpacing.md),

        // F. Claimed Specialty
        _buildTextField(
          controller: _specialtyController,
          label: 'Claimed Specialty',
          isRequired: false,
          placeholder: 'e.g. Cardiology',
          helperText: 'Add a specialty only if you can provide supporting credentials.',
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
        // Subtle Info Banner
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: Color(0xFF1D4ED8),
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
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

        // A. BMDC Registration Certificate (Required)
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
          onDocumentRemoved: () {
            setState(() {
              _bmdcCertDoc = null;
              _hasChanges = true;
            });
          },
        ),

        const SizedBox(height: AppSpacing.md),

        // B. Primary Degree Certificate (Required)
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
          onDocumentRemoved: () {
            setState(() {
              _primaryDegreeDoc = null;
              _hasChanges = true;
            });
          },
        ),

        const SizedBox(height: AppSpacing.md),

        // C. Specialty Qualification Proof (Required only if specialty entered)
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
          onDocumentRemoved: () {
            setState(() {
              _specialtyDoc = null;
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
        // A. Consultation Mode (100% Online Video Consultation)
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

        // B. Workplace / Affiliated Hospital (Optional)
        _buildTextField(
          controller: _workplaceController,
          label: 'Current Hospital / Workplace',
          isRequired: false,
          placeholder: 'e.g. Labaid Specialized Hospital',
          helperText: 'Affiliated hospital or medical institution (optional).',
          icon: Icons.local_hospital_outlined,
        ),

        const SizedBox(height: AppSpacing.lg),

        // C. Review Summary
        VerificationReviewSummary(
          legalName: _legalNameController.text.trim(),
          photoLabel: _selectedPhotoLabel,
          photoPath: _selectedPhotoPath,
          qualification: _selectedQualification ?? 'MBBS',
          bmdcNumber: _bmdcController.text.trim(),
          institution: _institutionController.text.trim(),
          specialty: _specialtyController.text.trim(),
          bmdcCertDoc: _bmdcCertDoc,
          primaryDegreeDoc: _primaryDegreeDoc,
          specialtyDoc: _specialtyDoc,
          workplace: _workplaceController.text.trim(),
          consultationMode: _selectedConsultationMode ?? 'Online Video Consultation',
          onEditStep: (step) {
            setState(() => _currentStep = step);
          },
        ),

        const SizedBox(height: AppSpacing.lg),

        // E. Declaration Checkbox (Required)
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

  // Helper text field builder
  Widget _buildTextField({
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
                style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: placeholder,
            prefixIcon: icon != null ? Icon(icon, size: 20, color: AppColors.textSecondary) : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: errorText != null ? AppColors.error : AppColors.borderLight,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: errorText != null ? AppColors.error : AppColors.primary,
                width: 1.8,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.error_outline_rounded, size: 14, color: AppColors.error),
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
