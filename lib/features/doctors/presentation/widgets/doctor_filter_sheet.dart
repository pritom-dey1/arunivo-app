import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';

class DoctorFilterCriteria {
  final String? specialty;
  final String? area;
  final int? maxFee;
  final String? availability;

  const DoctorFilterCriteria({
    this.specialty,
    this.area,
    this.maxFee,
    this.availability,
  });

  bool get hasActiveFilters =>
      specialty != null ||
      area != null ||
      maxFee != null ||
      availability != null;

  DoctorFilterCriteria copyWith({
    String? Function()? specialty,
    String? Function()? area,
    int? Function()? maxFee,
    String? Function()? availability,
  }) {
    return DoctorFilterCriteria(
      specialty: specialty != null ? specialty() : this.specialty,
      area: area != null ? area() : this.area,
      maxFee: maxFee != null ? maxFee() : this.maxFee,
      availability: availability != null ? availability() : this.availability,
    );
  }
}

/// Mobile-friendly bottom sheet for multi-criteria doctor filtering.
class DoctorFilterSheet extends StatefulWidget {
  final DoctorFilterCriteria initialFilters;
  final ValueChanged<DoctorFilterCriteria> onApply;

  const DoctorFilterSheet({
    super.key,
    required this.initialFilters,
    required this.onApply,
  });

  static Future<DoctorFilterCriteria?> show(
    BuildContext context, {
    required DoctorFilterCriteria initialFilters,
  }) {
    return showModalBottomSheet<DoctorFilterCriteria>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: const Duration(milliseconds: 380),
        reverseDuration: const Duration(milliseconds: 280),
      ),
      builder: (context) => DoctorFilterSheet(
        initialFilters: initialFilters,
        onApply: (filters) => Navigator.pop(context, filters),
      ),
    );
  }

  @override
  State<DoctorFilterSheet> createState() => _DoctorFilterSheetState();
}

class _DoctorFilterSheetState extends State<DoctorFilterSheet> {
  late String? _selectedSpecialty;
  late String? _selectedArea;
  late int? _selectedMaxFee;
  late String? _selectedAvailability;

  final List<String> _specialties = [
    'General Medicine',
    'Cardiology',
    'Pediatrics',
    'Gynecology & Obstetrics',
    'Dermatology',
    'Orthopedics',
  ];

  @override
  void initState() {
    super.initState();
    _selectedSpecialty = widget.initialFilters.specialty;
    _selectedArea = widget.initialFilters.area;
    _selectedMaxFee = widget.initialFilters.maxFee;
    _selectedAvailability = widget.initialFilters.availability;
  }

  void _reset() {
    setState(() {
      _selectedSpecialty = null;
      _selectedArea = null;
      _selectedMaxFee = null;
      _selectedAvailability = null;
    });
  }

  void _apply() {
    widget.onApply(
      DoctorFilterCriteria(
        specialty: _selectedSpecialty,
        area: _selectedArea,
        maxFee: _selectedMaxFee,
        availability: _selectedAvailability,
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
                  const Text(
                    'Filter Doctors',
                    style: AppTypography.headlineSmall,
                  ),
                  TextButton(
                    onPressed: _reset,
                    child: Text(
                      'Reset All',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.primary,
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

                    // Specialty Section
                    const Text(
                      'Medical Specialty',
                      style: AppTypography.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _specialties.map((spec) {
                        final isSelected = _selectedSpecialty == spec;
                        return FilterChip(
                          label: Text(spec),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedSpecialty = selected ? spec : null;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Max Fee Section
                    const Text(
                      'Maximum Consultation Fee',
                      style: AppTypography.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        _FeeChip(
                          label: 'Up to ৳800',
                          value: 800,
                          selectedValue: _selectedMaxFee,
                          onSelected: (val) =>
                              setState(() => _selectedMaxFee = val),
                        ),
                        _FeeChip(
                          label: 'Up to ৳1000',
                          value: 1000,
                          selectedValue: _selectedMaxFee,
                          onSelected: (val) =>
                              setState(() => _selectedMaxFee = val),
                        ),
                        _FeeChip(
                          label: 'Up to ৳1200',
                          value: 1200,
                          selectedValue: _selectedMaxFee,
                          onSelected: (val) =>
                              setState(() => _selectedMaxFee = val),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Availability Section
                    const Text(
                      'Availability',
                      style: AppTypography.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        FilterChip(
                          label: const Text('Available Today'),
                          selected: _selectedAvailability == 'Today',
                          onSelected: (selected) {
                            setState(() {
                              _selectedAvailability = selected ? 'Today' : null;
                            });
                          },
                        ),
                        FilterChip(
                          label: const Text('Available Tomorrow'),
                          selected: _selectedAvailability == 'Tomorrow',
                          onSelected: (selected) {
                            setState(() {
                              _selectedAvailability = selected
                                  ? 'Tomorrow'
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
                label: 'Show Doctors',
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

class _FeeChip extends StatelessWidget {
  final String label;
  final int value;
  final int? selectedValue;
  final ValueChanged<int?> onSelected;

  const _FeeChip({
    required this.label,
    required this.value,
    required this.selectedValue,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedValue == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => onSelected(selected ? value : null),
    );
  }
}
