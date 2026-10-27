import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../data/models/doctor_model.dart';
import '../../data/sample_doctors.dart';
import '../widgets/doctor_card.dart';
import '../widgets/doctor_filter_sheet.dart';
import 'doctor_profile_screen.dart';

/// Screen listing verified doctors with search, multi-criteria filtering, and profile navigation.
class DoctorListingScreen extends StatefulWidget {
  final String? initialSpecialty;
  final String? initialQuery;

  const DoctorListingScreen({
    super.key,
    this.initialSpecialty,
    this.initialQuery,
  });

  @override
  State<DoctorListingScreen> createState() => _DoctorListingScreenState();
}

class _DoctorListingScreenState extends State<DoctorListingScreen> {
  final TextEditingController _searchController = TextEditingController();
  late DoctorFilterCriteria _filters;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _filters = DoctorFilterCriteria(specialty: widget.initialSpecialty);
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchQuery = widget.initialQuery!;
      _searchController.text = widget.initialQuery!;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DoctorModel> get _filteredDoctors {
    return kSampleDoctors.where((doctor) {
      // Search query filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesName = doctor.name.toLowerCase().contains(query);
        final matchesSpecialty = doctor.specialty.toLowerCase().contains(query);
        final matchesArea = doctor.chamberArea.toLowerCase().contains(query);
        final matchesDegrees = doctor.degrees.toLowerCase().contains(query);
        if (!matchesName &&
            !matchesSpecialty &&
            !matchesArea &&
            !matchesDegrees) {
          return false;
        }
      }

      // Specialty filter
      if (_filters.specialty != null && _filters.specialty!.isNotEmpty) {
        if (!doctor.specialty.toLowerCase().contains(
          _filters.specialty!.toLowerCase(),
        )) {
          return false;
        }
      }

      // Area filter
      if (_filters.area != null && _filters.area!.isNotEmpty) {
        if (!doctor.chamberArea.toLowerCase().contains(
          _filters.area!.toLowerCase(),
        )) {
          return false;
        }
      }

      // Max Fee filter
      if (_filters.maxFee != null) {
        if (doctor.consultationFee > _filters.maxFee!) {
          return false;
        }
      }

      // Availability filter
      if (_filters.availability != null) {
        if (_filters.availability == 'Today' &&
            !doctor.nextAvailable.contains('Today')) {
          return false;
        }
        if (_filters.availability == 'Tomorrow' &&
            !doctor.nextAvailable.contains('Tomorrow')) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  Future<void> _openFilterSheet() async {
    final updated = await DoctorFilterSheet.show(
      context,
      initialFilters: _filters,
    );
    if (updated != null) {
      setState(() => _filters = updated);
    }
  }

  void _clearAllFilters() {
    setState(() {
      _filters = const DoctorFilterCriteria();
      _searchController.clear();
      _searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final doctors = _filteredDoctors;
    final hasFilters = _filters.hasActiveFilters || _searchQuery.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Doctors'),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: _filters.hasActiveFilters,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.tune_rounded, color: AppColors.navy),
            ),
            tooltip: 'Filter Doctors',
            onPressed: _openFilterSheet,
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input Header
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: AppSearchField(
                controller: _searchController,
                hintText: 'Search by doctor, specialty, area...',
                onChanged: (val) => setState(() => _searchQuery = val),
                onClear: () => setState(() => _searchQuery = ''),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.tune_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  onPressed: _openFilterSheet,
                ),
              ),
            ),

            // Active Filter Chips (if any)
            if (hasFilters)
              Container(
                height: 38,
                margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  children: [
                    if (_filters.specialty != null)
                      _FilterTag(
                        label: _filters.specialty!,
                        onRemove: () => setState(
                          () => _filters = _filters.copyWith(
                            specialty: () => null,
                          ),
                        ),
                      ),
                    if (_filters.area != null)
                      _FilterTag(
                        label: _filters.area!,
                        onRemove: () => setState(
                          () => _filters = _filters.copyWith(area: () => null),
                        ),
                      ),
                    if (_filters.maxFee != null)
                      _FilterTag(
                        label: '≤ ৳${_filters.maxFee}',
                        onRemove: () => setState(
                          () =>
                              _filters = _filters.copyWith(maxFee: () => null),
                        ),
                      ),
                    if (_filters.availability != null)
                      _FilterTag(
                        label: _filters.availability!,
                        onRemove: () => setState(
                          () => _filters = _filters.copyWith(
                            availability: () => null,
                          ),
                        ),
                      ),
                    ActionChip(
                      label: const Text(
                        'Clear All',
                        style: TextStyle(fontSize: 12),
                      ),
                      onPressed: _clearAllFilters,
                      backgroundColor: AppColors.surfaceVariant,
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                    ),
                  ],
                ),
              ),

            // Results summary bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${doctors.length} verified ${doctors.length == 1 ? 'doctor' : 'doctors'} in Bangladesh',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Demo Directory',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),

            // Doctor List or Empty State
            Expanded(
              child: doctors.isEmpty
                  ? AppEmptyState(
                      icon: Icons.person_search_rounded,
                      title: 'No Doctors Found',
                      description: 'We couldn\'t find any verified doctors matching your current filters. Try resetting filters or searching for another specialty.',
                      actionLabel: 'Reset Filters',
                      onAction: _clearAllFilters,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.xxl,
                      ),
                      itemCount: doctors.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final doctor = doctors[index];
                        return DoctorCard(
                          doctor: doctor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DoctorProfileScreen(doctor: doctor),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTag extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _FilterTag({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: Chip(
        label: Text(label),
        labelStyle: AppTypography.labelSmall.copyWith(color: AppColors.primary),
        backgroundColor: AppColors.primaryContainer,
        deleteIcon: const Icon(
          Icons.close_rounded,
          size: 14,
          color: AppColors.primary,
        ),
        onDeleted: onRemove,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      ),
    );
  }
}
