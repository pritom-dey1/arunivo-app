import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../data/blood_state_controller.dart';
import '../../data/hospital_directory_service.dart';
import '../../data/models/blood_request_model.dart';

/// Multi-step modal bottom sheet allowing patients or family members to create
/// a blood request in the local prototype feed.
class BloodRequestBottomSheet extends StatefulWidget {
  final VoidCallback? onSubmitted;

  const BloodRequestBottomSheet({super.key, this.onSubmitted});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: const Duration(milliseconds: 380),
        reverseDuration: const Duration(milliseconds: 280),
      ),
      builder: (context) => const BloodRequestBottomSheet(),
    );
  }

  @override
  State<BloodRequestBottomSheet> createState() =>
      _BloodRequestBottomSheetState();
}

class _BloodRequestBottomSheetState extends State<BloodRequestBottomSheet> {
  int _currentStep = 0;

  // Step 1: Blood requirement
  String _selectedBloodGroup = 'O+';
  static const String _selectedComponentType = 'Whole Blood';
  String _selectedCondition = 'Emergency Surgery';
  int _units = 1;
  DateTime _requiredDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _requiredTime = const TimeOfDay(hour: 10, minute: 0);
  BloodUrgencyLevel _urgency = BloodUrgencyLevel.standard;

  // Step 2: Hospital and contact
  final _hospitalController = TextEditingController();
  final _areaController = TextEditingController();
  final _patientNameController = TextEditingController();
  final _wardBedController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _coordinationNoteController = TextEditingController();
  String _selectedDistrict = 'Dhaka';
  String _selectedRelationship = 'Brother';
  HospitalModel? _selectedHospital;
  List<HospitalModel> _hospitalSuggestions = const [];

  // Step 3: Review and consent
  bool _authorizedConsent = false;

  // Validation errors
  String? _hospitalError;
  String? _areaError;
  String? _contactNameError;
  String? _contactPhoneError;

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

  final List<String> _relationships = [
    'Self',
    'Brother',
    'Sister',
    'Parent',
    'Child',
    'Spouse',
    'Relative',
    'Attendant / Friend',
  ];

  @override
  void initState() {
    super.initState();
    HospitalDirectoryService.instance.syncFromDatabase();
  }

  @override
  void dispose() {
    _hospitalController.dispose();
    _areaController.dispose();
    _patientNameController.dispose();
    _wardBedController.dispose();
    _contactNameController.dispose();
    _contactPhoneController.dispose();
    _coordinationNoteController.dispose();
    super.dispose();
  }

  bool _isDirty() {
    return _hospitalController.text.isNotEmpty ||
        _patientNameController.text.isNotEmpty ||
        _wardBedController.text.isNotEmpty ||
        _contactNameController.text.isNotEmpty ||
        _contactPhoneController.text.isNotEmpty;
  }

  Future<bool> _onWillPop() async {
    if (!_isDirty() || _currentStep == 0) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard Request?'),
        content: const Text(
          'You have unsaved information. Are you sure you want to discard this request?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Editing'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  bool _validateStep1() {
    if (_units < 1) return false;
    return true;
  }

  bool _validateStep2() {
    var valid = true;
    setState(() {
      if (_hospitalController.text.trim().isEmpty) {
        _hospitalError = 'Hospital name is required';
        valid = false;
      } else {
        _hospitalError = null;
      }

      if (_areaController.text.trim().isEmpty) {
        _areaError = 'Area is required';
        valid = false;
      } else {
        _areaError = null;
      }

      if (_contactNameController.text.trim().isEmpty) {
        _contactNameError = 'Contact name is required';
        valid = false;
      } else {
        _contactNameError = null;
      }

      final phone = _contactPhoneController.text.trim();
      if (phone.isEmpty) {
        _contactPhoneError = 'Contact phone is required';
        valid = false;
      } else if (phone.replaceAll(RegExp(r'[^0-9]'), '').length < 10) {
        _contactPhoneError = 'Enter a valid Bangladesh phone number';
        valid = false;
      } else {
        _contactPhoneError = null;
      }
    });
    return valid;
  }

  void _submitRequest() {
    if (!_authorizedConsent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please acknowledge authorization to submit.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final extraDetails = [
      if (_patientNameController.text.trim().isNotEmpty)
        'Patient: ${_patientNameController.text.trim()}',
      if (_wardBedController.text.trim().isNotEmpty)
        'Ward/Bed: ${_wardBedController.text.trim()}',
    ].join(' | ');

    final combinedNote = [
      if (extraDetails.isNotEmpty) '[$extraDetails]',
      if (_coordinationNoteController.text.trim().isNotEmpty)
        _coordinationNoteController.text.trim(),
    ].join(' ');

    final newReq = BloodRequestModel(
      id: 'REQ-BD-${DateTime.now().millisecondsSinceEpoch}-${DateTime.now().microsecond % 1000}',
      bloodGroup: _selectedBloodGroup,
      componentType: _selectedComponentType,
      patientCondition: _selectedCondition,
      unitsRequested: _units,
      unitsCollected: 0,
      hospitalName: _hospitalController.text.trim(),
      district: _selectedDistrict,
      area: _areaController.text.trim(),
      requiredDate: _requiredDate,
      requiredTime: _requiredTime.format(context),
      urgency: _urgency,
      status: BloodRequestStatus.active,
      receiptConfirmation: BloodReceiptConfirmation.awaitingConfirmation,
      contactName: _contactNameController.text.trim(),
      contactPhone: _contactPhoneController.text.trim(),
      relationshipToPatient: _selectedRelationship,
      coordinationNote: combinedNote.isEmpty ? null : combinedNote,
      createdAt: DateTime.now(),
      isCreatedByCurrentUser: true,
    );

    BloodStateController().addBloodRequest(newReq);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop(false);
        }
      },
      child: Align(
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

                  // Header with title and close button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Create Blood Request',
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
                        onPressed: () async {
                          final shouldPop = await _onWillPop();
                          if (shouldPop && context.mounted) {
                            Navigator.of(context).pop(false);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Step progress bar
                  Row(
                    children: List.generate(3, (index) {
                      final isDone = index <= _currentStep;
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDone
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Scrollable Form content
                  Flexible(
                    child: SingleChildScrollView(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: _buildStepContent(),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Bottom Navigation Controls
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
                      if (_currentStep > 0)
                        const SizedBox(width: AppSpacing.md),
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
                                  backgroundColor: AppColors.bloodRed,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _submitRequest,
                                child: const Text(
                                  'Submit request',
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
),
);
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return 'Requirement';
      case 1:
        return 'Hospital & Contact';
      case 2:
        return 'Review & Consent';
      default:
        return '';
    }
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1Requirement();
      case 1:
        return _buildStep2HospitalAndContact();
      case 2:
        return _buildStep3ReviewAndConsent();
      default:
        return const SizedBox.shrink();
    }
  }

  // STEP 1: Blood Requirement
  Widget _buildStep1Requirement() {
    return Column(
      key: const ValueKey(0),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Blood group needed',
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
        const SizedBox(height: AppSpacing.md),

        // Patient Case / Reason
        const Text(
          'Medical case / transfusion reason',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: AppSpacing.xs),
        DropdownButtonFormField<String>(
          initialValue: _selectedCondition,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.medical_information_outlined, size: 18),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          items: BloodCompatibilityHelper.commonConditions.map((cond) {
            return DropdownMenuItem(
              value: cond,
              child: Text(cond, style: const TextStyle(fontSize: 13)),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _selectedCondition = val);
          },
        ),
        const SizedBox(height: AppSpacing.lg),

        // Units counter
        const Text(
          'Number of units requested',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_rounded),
                    onPressed: _units > 1
                        ? () => setState(() => _units--)
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '$_units ${_units == 1 ? 'unit' : 'units'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_rounded),
                    onPressed: _units < 8
                        ? () => setState(() => _units++)
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Typical hospital requirements range from 1 to 4 units.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 11.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Required Date & Time Pickers
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Required date',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _requiredDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (picked != null) {
                        setState(() => _requiredDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${_requiredDate.day}/${_requiredDate.month}/${_requiredDate.year}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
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
                  const Text(
                    'Required time',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  InkWell(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _requiredTime,
                      );
                      if (picked != null) {
                        setState(() => _requiredTime = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _requiredTime.format(context),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Reported Urgency
        const Text(
          'Reported urgency',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 4),
        Text(
          'Note: Urgency is requester-provided for coordination, not medically verified.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Standard')),
                selected: _urgency == BloodUrgencyLevel.standard,
                selectedColor: AppColors.primaryContainer,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _urgency == BloodUrgencyLevel.standard
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                onSelected: (val) {
                  if (val) {
                    setState(() => _urgency = BloodUrgencyLevel.standard);
                  }
                },
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: ChoiceChip(
                label: const Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 14,
                        color: AppColors.bloodRed,
                      ),
                      SizedBox(width: 4),
                      Text('Urgent'),
                    ],
                  ),
                ),
                selected: _urgency == BloodUrgencyLevel.urgent,
                selectedColor: AppColors.bloodRedContainer,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _urgency == BloodUrgencyLevel.urgent
                      ? AppColors.bloodRed
                      : AppColors.textSecondary,
                ),
                onSelected: (val) {
                  if (val) {
                    setState(() => _urgency = BloodUrgencyLevel.urgent);
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // STEP 2: Hospital and Contact
  Widget _buildStep2HospitalAndContact() {
    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hospital Name with 64-District Autocomplete
        TextFormField(
          controller: _hospitalController,
          onChanged: (value) {
            final trimmed = value.trim();
            setState(() {
              if (_selectedHospital != null &&
                  _selectedHospital!.name != trimmed) {
                _selectedHospital = null;
              }
              if (trimmed.isEmpty) {
                _hospitalSuggestions = const [];
              } else {
                _hospitalSuggestions = HospitalDirectoryService.instance.search(
                  trimmed,
                  preferredDistrict: _selectedDistrict,
                  limit: 5,
                );
              }
              if (_hospitalError != null && trimmed.isNotEmpty) {
                _hospitalError = null;
              }
            });
          },
          decoration: InputDecoration(
            labelText: 'Hospital Name *',
            hintText: 'Type name or short code (e.g. DMCH, CMCH, Square)',
            errorText: _hospitalError,
            prefixIcon: const Icon(Icons.local_hospital_outlined, size: 20),
            suffixIcon: _hospitalController.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear hospital',
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    onPressed: () {
                      setState(() {
                        _hospitalController.clear();
                        _selectedHospital = null;
                        _hospitalSuggestions = const [];
                      });
                    },
                  )
                : const Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),

        // Verified Hospital Selected Badge
        if (_selectedHospital != null) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.successContainer,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.success.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  size: 15,
                  color: AppColors.success,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Verified ${_selectedHospital!.categoryLabel} • Auto-filled ${_selectedHospital!.area}, ${_selectedHospital!.district}',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.onSuccessContainer,
                      fontWeight: FontWeight.w600,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Live Autocomplete Suggestions Panel
        if (_hospitalSuggestions.isNotEmpty && _selectedHospital == null) ...[
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxHeight: 210),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(11),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 13,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Verified Hospitals (Tap to auto-fill)',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          setState(() => _hospitalSuggestions = const []);
                        },
                        child: const Text(
                          'Dismiss',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: _hospitalSuggestions.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) {
                      final hospital = _hospitalSuggestions[index];
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedHospital = hospital;
                            _hospitalController.text = hospital.name;
                            _selectedDistrict = hospital.district;
                            _areaController.text = hospital.area;
                            _hospitalSuggestions = const [];
                            _hospitalError = null;
                            _areaError = null;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_hospital_rounded,
                                size: 17,
                                color: AppColors.bloodRed,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      hospital.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${hospital.area}, ${hospital.district}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  hospital.categoryLabel,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),

        // District & Area
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                key: ValueKey(_selectedDistrict),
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
                      style: const TextStyle(fontSize: 13.5),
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
                  labelText: 'Area / Thana *',
                  hintText: 'e.g. Bakshibazar',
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

        // Patient Name & Ward/Bed No. (Crucial for BD Hospital Requisition)
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _patientNameController,
                decoration: InputDecoration(
                  labelText: 'Patient Name (Optional)',
                  hintText: 'e.g. Mohammad Ali',
                  prefixIcon: const Icon(Icons.person_rounded, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextFormField(
                controller: _wardBedController,
                decoration: InputDecoration(
                  labelText: 'Ward / Cabin / Bed (Optional)',
                  hintText: 'e.g. Ward 4, Bed 12',
                  prefixIcon: const Icon(Icons.meeting_room_outlined, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Contact Name
        TextFormField(
          controller: _contactNameController,
          decoration: InputDecoration(
            labelText: 'Contact Person Name *',
            hintText: 'Attendant or requester name',
            errorText: _contactNameError,
            prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Contact Phone
        TextFormField(
          controller: _contactPhoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'Contact Phone Number *',
            hintText: '+880 1711-000000',
            errorText: _contactPhoneError,
            prefixIcon: const Icon(Icons.phone_outlined, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Relationship
        DropdownButtonFormField<String>(
          initialValue: _selectedRelationship,
          decoration: InputDecoration(
            labelText: 'Relationship to Patient (Optional)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: _relationships.map((r) {
            return DropdownMenuItem(value: r, child: Text(r));
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _selectedRelationship = val);
          },
        ),
        const SizedBox(height: AppSpacing.md),

        // Safe coordination note
        TextFormField(
          controller: _coordinationNoteController,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: 'Short Coordination Note (Optional)',
            hintText: 'e.g., Surgery scheduled for tomorrow noon',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 6),

        // Privacy Helper text
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.privacy_tip_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Do not include diagnosis, identity documents, or private medical details.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // STEP 3: Review and Consent
  Widget _buildStep3ReviewAndConsent() {
    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary Card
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
                  Row(
                    children: [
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
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$_units ${_units == 1 ? 'unit' : 'units'} requested',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  if (_urgency == BloodUrgencyLevel.urgent)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bloodRedContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Urgent',
                        style: TextStyle(
                          color: AppColors.bloodRed,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _hospitalController.text.trim().isEmpty
                    ? 'Hospital specified'
                    : _hospitalController.text.trim(),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                '${_areaController.text.trim()}, $_selectedDistrict',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Required on ${_requiredDate.day}/${_requiredDate.month}/${_requiredDate.year} at ${_requiredTime.format(context)}',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Case: $_selectedCondition',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Anti-Scam Safety Banner
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: AppColors.bloodRedContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.bloodRed.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.gpp_maybe_rounded,
                size: 16,
                color: AppColors.bloodRed,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'সতর্কতা: রক্তদান সম্পূর্ণ বিনামূল্যে। যাতায়াত ভাড়া বা ব্লাড টেস্টের কথা বলে কাউকে অগ্রিম বিকাশ/নগদে টাকা পাঠাবেন না।',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.navy,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Visibility boundaries disclosure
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
                    Icons.visibility_outlined,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'What will be visible publicly on the card',
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '• Blood group, units, hospital name, and area\n• Required date and time, and reported urgency',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: AppColors.secondaryDark,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'What remains private',
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '• Contact phone number and relationship to patient\n• Private contact is shared only upon mutual offer confirmation',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Checkbox
        CheckboxListTile(
          value: _authorizedConsent,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            'I confirm I am authorized to request blood on behalf of the patient.',
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          onChanged: (val) => setState(() => _authorizedConsent = val ?? false),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Mandatory Disclaimer
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: AppColors.warningContainer,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: AppColors.onWarningContainer,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Disclaimer: Arunivo coordinates voluntary communication and does not guarantee blood availability.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onWarningContainer,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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
