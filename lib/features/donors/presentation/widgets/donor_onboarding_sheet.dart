import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../blood_requests/data/blood_state_controller.dart';
import '../../../blood_requests/data/hospital_directory_service.dart';
import '../../../blood_requests/data/models/blood_request_model.dart';

/// Reusable multi-step modal bottom sheet for voluntary donor onboarding.
///
/// Designed with privacy consciousness:
/// - Collects basic contact & self-reported blood group
/// - Explicitly does not collect National ID, medical history, or clinical records
/// - Does not calculate or assert medical eligibility
/// - Clarifies that final suitability is evaluated at the donation facility
class DonorOnboardingBottomSheet extends StatefulWidget {
  final VoidCallback? onCompleted;

  const DonorOnboardingBottomSheet({super.key, this.onCompleted});

  static Future<bool?> show(BuildContext context, {VoidCallback? onCompleted}) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: const Duration(milliseconds: 380),
        reverseDuration: const Duration(milliseconds: 280),
      ),
      builder: (context) =>
          DonorOnboardingBottomSheet(onCompleted: onCompleted),
    );
  }

  @override
  State<DonorOnboardingBottomSheet> createState() =>
      _DonorOnboardingBottomSheetState();
}

class _DonorOnboardingBottomSheetState
    extends State<DonorOnboardingBottomSheet> {
  int _currentStep = 0;

  // Step 1: Basic Information
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _areaController = TextEditingController(text: 'Panchlaish');
  final _ageController = TextEditingController(text: '27');
  String _selectedDistrict = 'Chattogram';

  @override
  void initState() {
    super.initState();
    final user = AuthController.instance.currentUser;
    final defaultName = user != null && user.fullName.trim().isNotEmpty
        ? user.fullName.trim()
        : 'Pritom Dey';
    final defaultPhone = user != null && user.phone.trim().isNotEmpty
        ? user.phone.trim()
        : '+880 1812-345678';
    _nameController = TextEditingController(text: defaultName);
    _phoneController = TextEditingController(text: defaultPhone);
  }

  // Step 2: Donor Details
  String _selectedBloodGroup = 'O+';
  bool _hasNotDonatedBefore = false;
  DateTime? _lastDonationDate;
  bool _willingToBeContacted = true;
  final _preferredAreaController = TextEditingController();

  // Step 3: Privacy & Acknowledgements
  bool _contactSharingConsent = true;
  bool _alertPreference = true;
  bool _facilityAssessmentAcknowledgement = false;

  // Validation
  String? _nameError;
  String? _phoneError;
  String? _areaError;
  String? _ageError;

  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  final List<String> _districts = HospitalDirectoryService.all64Districts;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _areaController.dispose();
    _ageController.dispose();
    _preferredAreaController.dispose();
    super.dispose();
  }

  bool _validateStep1() {
    var valid = true;
    setState(() {
      if (_nameController.text.trim().isEmpty) {
        _nameError = 'Full name is required';
        valid = false;
      } else {
        _nameError = null;
      }

      final phone = _phoneController.text.trim();
      if (phone.isEmpty) {
        _phoneError = 'Phone number is required';
        valid = false;
      } else if (phone.replaceAll(RegExp(r'[^0-9]'), '').length < 10) {
        _phoneError = 'Valid phone number required';
        valid = false;
      } else {
        _phoneError = null;
      }

      if (_areaController.text.trim().isEmpty) {
        _areaError = 'Area is required';
        valid = false;
      } else {
        _areaError = null;
      }

      final age = int.tryParse(_ageController.text.trim());
      if (age == null || age < 18 || age > 75) {
        _ageError = 'Age must be between 18 and 75';
        valid = false;
      } else {
        _ageError = null;
      }
    });
    return valid;
  }

  bool _validateStep2() {
    return true;
  }

  void _saveDonorProfile() {
    if (!_facilityAssessmentAcknowledgement) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please acknowledge the facility clinical assessment requirement.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final profile = DonorProfileModel(
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      district: _selectedDistrict,
      area: _areaController.text.trim(),
      bloodGroup: _selectedBloodGroup,
      lastDonationDate: _hasNotDonatedBefore
          ? 'First-time donor'
          : (_lastDonationDate != null
                ? '${_lastDonationDate!.day}/${_lastDonationDate!.month}/${_lastDonationDate!.year}'
                : 'Over 6 months ago'),
      lastDonatedAt: _hasNotDonatedBefore ? null : _lastDonationDate,
      hasNotDonatedBefore: _hasNotDonatedBefore,
      willingToBeContacted: _willingToBeContacted,
      preferredArea: _preferredAreaController.text.trim().isEmpty
          ? null
          : _preferredAreaController.text.trim(),
      registeredAt: DateTime.now(),
    );

    BloodStateController().saveDonorProfile(profile);

    Navigator.of(context).pop(true);
    widget.onCompleted?.call();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your voluntary donor profile is ready.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: MediaQuery.sizeOf(context).height * 0.90,
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.95),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.14),
                    blurRadius: 30,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              MediaQuery.paddingOf(context).bottom +
                  (bottomInset > 0 ? bottomInset + 12 : AppSpacing.lg),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top drag handle
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Voluntary Donor Onboarding',
                          style: AppTypography.titleLarge.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Step ${_currentStep + 1} of 3 • ${_getStepTitle()}',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),

                // Progress bar
                Row(
                  children: List.generate(3, (index) {
                    final isDone = index <= _currentStep;
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDone ? AppColors.primary : AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: AppSpacing.md),

                // Step content
                Flexible(
                  child: SingleChildScrollView(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _buildStepContent(),
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Controls
                Row(
                  children: [
                    if (_currentStep > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() => _currentStep--);
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.border),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Back'),
                        ),
                      ),
                    if (_currentStep > 0) const SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 2,
                      child: _currentStep < 2
                          ? AppButton.primary(
                              label: 'Continue',
                              onPressed: () {
                                if (_currentStep == 0 && _validateStep1()) {
                                  setState(() => _currentStep = 1);
                                } else if (_currentStep == 1 &&
                                    _validateStep2()) {
                                  setState(() => _currentStep = 2);
                                }
                              },
                            )
                          : FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _saveDonorProfile,
                              child: const Text(
                                'Save donor profile',
                                style: TextStyle(
                                  fontSize: 14,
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
          ),
        ),
      ),
    ),
  ),
),
);
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return 'Basic Information';
      case 1:
        return 'Donor Information';
      case 2:
        return 'Privacy & Consent';
      default:
        return '';
    }
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1BasicInfo();
      case 1:
        return _buildStep2DonorInfo();
      case 2:
        return _buildStep3PrivacyAndConsent();
      default:
        return const SizedBox.shrink();
    }
  }

  // STEP 1: Basic Information
  Widget _buildStep1BasicInfo() {
    return Column(
      key: const ValueKey(0),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: 'Full Name *',
            hintText: 'Enter your legal name',
            errorText: _nameError,
            prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'Phone Number *',
            hintText: '+880 1812-345678',
            errorText: _phoneError,
            prefixIcon: const Icon(Icons.phone_outlined, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _selectedDistrict,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'District *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _districts.map((d) {
                  return DropdownMenuItem(
                    value: d,
                    child: Text(
                      d,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedDistrict = val);
                },
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextFormField(
                controller: _areaController,
                decoration: InputDecoration(
                  labelText: 'Area / Location *',
                  hintText: 'e.g. Panchlaish',
                  errorText: _areaError,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _ageController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Age (for basic profile info) *',
            hintText: 'e.g. 27',
            errorText: _ageError,
            prefixIcon: const Icon(Icons.cake_outlined, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Age is collected for general profile context only. Arunivo does not calculate clinical eligibility.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // STEP 2: Donor Information
  Widget _buildStep2DonorInfo() {
    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Self-reported blood group *',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _bloodGroups.map((group) {
            final isSelected = _selectedBloodGroup == group;
            return ChoiceChip(
              label: Text(group),
              selected: isSelected,
              selectedColor: AppColors.bloodRedContainer,
              side: BorderSide(
                color: isSelected ? AppColors.bloodRed : AppColors.border,
                width: 1.2,
              ),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.bloodRed : AppColors.navy,
              ),
              onSelected: (val) {
                if (val) setState(() => _selectedBloodGroup = group);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Last donation date
        const Text(
          'Last blood donation date',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: AppSpacing.xs),
        CheckboxListTile(
          value: _hasNotDonatedBefore,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text(
            'I have not donated blood before (First-time donor)',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          onChanged: (val) {
            setState(() {
              _hasNotDonatedBefore = val ?? false;
              if (_hasNotDonatedBefore) _lastDonationDate = null;
            });
          },
        ),
        if (!_hasNotDonatedBefore)
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate:
                    _lastDonationDate ??
                    DateTime.now().subtract(const Duration(days: 120)),
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => _lastDonationDate = picked);
              }
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.history_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _lastDonationDate != null
                          ? '${_lastDonationDate!.day}/${_lastDonationDate!.month}/${_lastDonationDate!.year}'
                          : 'Select last donation date (if known)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _lastDonationDate != null
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: AppSpacing.lg),

        // Willingness to be contacted
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _willingToBeContacted,
          title: const Text(
            'Currently willing to receive blood coordination',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          subtitle: const Text(
            'You can pause this at any time in your donor profile.',
            style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
          ),
          onChanged: (val) => setState(() => _willingToBeContacted = val),
        ),

        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _preferredAreaController,
          decoration: InputDecoration(
            labelText: 'Preferred Donation Area (Optional)',
            hintText: 'e.g. Panchlaish, Agrabad, or any near CMCH',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  // STEP 3: Privacy and Acknowledgements
  Widget _buildStep3PrivacyAndConsent() {
    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Review Card
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _nameController.text.trim().isEmpty
                        ? 'Donor Name'
                        : _nameController.text.trim(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bloodRedContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _selectedBloodGroup,
                      style: const TextStyle(
                        color: AppColors.bloodRed,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${_areaController.text.trim()}, $_selectedDistrict • Age ${_ageController.text.trim()}',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _hasNotDonatedBefore
                    ? 'First-time voluntary donor'
                    : (_lastDonationDate != null
                          ? 'Last donation: ${_lastDonationDate!.day}/${_lastDonationDate!.month}/${_lastDonationDate!.year}'
                          : 'Previous donor'),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Privacy Guarantees
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    size: 16,
                    color: AppColors.secondaryDark,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Privacy Protected',
                    style: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '• No National ID or medical documents are collected.\n• Your phone number is never exposed in public directories.\n• Contact is disclosed only when you explicitly offer to support a request.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        CheckboxListTile(
          value: _contactSharingConsent,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            'I consent to share contact information when I choose to offer a donation.',
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          onChanged: (val) =>
              setState(() => _contactSharingConsent = val ?? true),
        ),

        CheckboxListTile(
          value: _alertPreference,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            'Notify me about urgent requests in my district ($_selectedDistrict).',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          onChanged: (val) => setState(() => _alertPreference = val ?? true),
        ),

        const SizedBox(height: AppSpacing.xs),

        // Mandatory Facility Clinical Assessment Acknowledgement
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.warningContainer,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _facilityAssessmentAcknowledgement,
                onChanged: (val) => setState(
                  () => _facilityAssessmentAcknowledgement = val ?? false,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'I acknowledge that final donation suitability is assessed exclusively by qualified medical staff at the donation facility.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.onWarningContainer,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
