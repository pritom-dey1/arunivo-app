import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../data/hospital_directory_service.dart';
import '../../data/models/blood_request_model.dart';

/// Immutable model representing criteria for filtering blood requests.
class BloodFilterCriteria {
  final String? bloodGroup;
  final String? district;
  final BloodUrgencyLevel? urgency;

  const BloodFilterCriteria({this.bloodGroup, this.district, this.urgency});

  bool get hasActiveFilters =>
      bloodGroup != null || district != null || urgency != null;

  int get activeFilterCount {
    int count = 0;
    if (bloodGroup != null) count++;
    if (district != null) count++;
    if (urgency != null) count++;
    return count;
  }

  BloodFilterCriteria copyWith({
    String? Function()? bloodGroup,
    String? Function()? district,
    BloodUrgencyLevel? Function()? urgency,
  }) {
    return BloodFilterCriteria(
      bloodGroup: bloodGroup != null ? bloodGroup() : this.bloodGroup,
      district: district != null ? district() : this.district,
      urgency: urgency != null ? urgency() : this.urgency,
    );
  }
}

/// Mobile-friendly bottom sheet for filtering blood requests by blood group,
/// district, and urgency level.
///
/// Follows the design system conventions established in [DoctorFilterSheet].
class BloodFilterSheet extends StatefulWidget {
  final BloodFilterCriteria initialFilters;
  final ValueChanged<BloodFilterCriteria> onApply;

  const BloodFilterSheet({
    super.key,
    required this.initialFilters,
    required this.onApply,
  });

  static Future<BloodFilterCriteria?> show(
    BuildContext context, {
    required BloodFilterCriteria initialFilters,
  }) {
    return showModalBottomSheet<BloodFilterCriteria>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: const Duration(milliseconds: 380),
        reverseDuration: const Duration(milliseconds: 280),
      ),
      builder: (context) => BloodFilterSheet(
        initialFilters: initialFilters,
        onApply: (filters) => Navigator.pop(context, filters),
      ),
    );
  }

  @override
  State<BloodFilterSheet> createState() => _BloodFilterSheetState();
}

class _BloodFilterSheetState extends State<BloodFilterSheet> {
  late String? _selectedBloodGroup;
  late String? _selectedDistrict;
  late BloodUrgencyLevel? _selectedUrgency;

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

  final List<String> _districts = [
    'Dhaka',
    'Chattogram',
    'Sylhet',
    'Rajshahi',
    'Khulna',
    'Barishal',
    'Rangpur',
    'Mymensingh',
  ];

  @override
  void initState() {
    super.initState();
    _selectedBloodGroup = widget.initialFilters.bloodGroup;
    _selectedDistrict = widget.initialFilters.district;
    _selectedUrgency = widget.initialFilters.urgency;
  }

  void _reset() {
    setState(() {
      _selectedBloodGroup = null;
      _selectedDistrict = null;
      _selectedUrgency = null;
    });
  }

  void _apply() {
    widget.onApply(
      BloodFilterCriteria(
        bloodGroup: _selectedBloodGroup,
        district: _selectedDistrict,
        urgency: _selectedUrgency,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(28),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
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
          child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: AppSpacing.roundedFull,
              ),
            ),

            // Header with title and Reset
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Filter Blood Requests',
                      style: AppTypography.headlineSmall,
                    ),
                  ),
                  TextButton(
                    onPressed: _reset,
                    child: Text(
                      'Reset All',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),

            // Scrollable filter criteria
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.lg),

                    // Blood Group Section
                    Row(
                      children: [
                        const Icon(
                          Icons.water_drop_rounded,
                          size: 16,
                          color: AppColors.bloodRed,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Blood Group',
                          style: AppTypography.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _bloodGroups.map((group) {
                        final isSelected = _selectedBloodGroup == group;
                        return FilterChip(
                          label: Text(group),
                          selected: isSelected,
                          selectedColor: AppColors.bloodRedContainer,
                          checkmarkColor: AppColors.bloodRed,
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.bloodRed
                                : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? AppColors.bloodRed
                                : AppColors.navy,
                          ),
                          onSelected: (selected) {
                            setState(() {
                              _selectedBloodGroup = selected ? group : null;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // District / Area Section
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'District / Area',
                          style: AppTypography.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _districts.map((district) {
                        final isSelected = _selectedDistrict == district;
                        return FilterChip(
                          label: Text(district),
                          selected: isSelected,
                          selectedColor: AppColors.primaryContainer,
                          checkmarkColor: AppColors.primary,
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                          onSelected: (selected) {
                            setState(() {
                              _selectedDistrict = selected ? district : null;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<String?>(
                      key: ValueKey(_selectedDistrict),
                      initialValue: _selectedDistrict,
                      decoration: InputDecoration(
                        labelText: 'Or select from all 64 districts',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All 64 Districts (Any)'),
                        ),
                        ...HospitalDirectoryService.all64Districts.map(
                          (d) => DropdownMenuItem<String?>(
                            value: d,
                            child: Text(d),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        setState(() => _selectedDistrict = val);
                      },
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Urgency Level Section
                    Row(
                      children: [
                        const Icon(
                          Icons.bolt_rounded,
                          size: 16,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Urgency Level',
                          style: AppTypography.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        FilterChip(
                          label: const Text('Urgent Only'),
                          selected:
                              _selectedUrgency == BloodUrgencyLevel.urgent,
                          selectedColor: AppColors.bloodRedContainer,
                          checkmarkColor: AppColors.bloodRed,
                          side: BorderSide(
                            color: _selectedUrgency == BloodUrgencyLevel.urgent
                                ? AppColors.bloodRed
                                : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _selectedUrgency == BloodUrgencyLevel.urgent
                                ? AppColors.bloodRed
                                : AppColors.textPrimary,
                          ),
                          onSelected: (selected) {
                            setState(() {
                              _selectedUrgency = selected
                                  ? BloodUrgencyLevel.urgent
                                  : null;
                            });
                          },
                        ),
                        FilterChip(
                          label: const Text('Standard'),
                          selected:
                              _selectedUrgency == BloodUrgencyLevel.standard,
                          selectedColor: AppColors.secondaryContainer,
                          checkmarkColor: AppColors.secondary,
                          side: BorderSide(
                            color:
                                _selectedUrgency == BloodUrgencyLevel.standard
                                ? AppColors.secondary
                                : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color:
                                _selectedUrgency == BloodUrgencyLevel.standard
                                ? AppColors.secondaryDark
                                : AppColors.textPrimary,
                          ),
                          onSelected: (selected) {
                            setState(() {
                              _selectedUrgency = selected
                                  ? BloodUrgencyLevel.standard
                                  : null;
                            });
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ),

            const Divider(),
            // Bottom Action Bar
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppButton.primary(
                label: 'Show Requests',
                onPressed: _apply,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
  }
}
