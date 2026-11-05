import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../blood_requests/data/blood_state_controller.dart';
import '../../../blood_requests/data/hospital_directory_service.dart';
import '../../../blood_requests/data/models/blood_request_model.dart';

/// Modal bottom sheet allowing voluntary blood donors to update their details,
/// location, blood group, availability, and last donation date.
class DonorProfileEditSheet extends StatefulWidget {
  final DonorProfileModel profile;

  const DonorProfileEditSheet({super.key, required this.profile});

  static Future<bool?> show(
    BuildContext context, {
    required DonorProfileModel profile,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DonorProfileEditSheet(profile: profile),
    );
  }

  @override
  State<DonorProfileEditSheet> createState() => _DonorProfileEditSheetState();
}

class _DonorProfileEditSheetState extends State<DonorProfileEditSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _areaController;
  late final TextEditingController _preferredAreaController;

  late String _selectedBloodGroup;
  late String _selectedDistrict;
  late bool _willingToBeContacted;
  DateTime? _lastDonationDate;
  bool _hasNotDonatedBefore = false;

  final List<String> _bloodGroups = const [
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
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _phoneController = TextEditingController(text: widget.profile.phone);
    _areaController = TextEditingController(text: widget.profile.area);
    _preferredAreaController =
        TextEditingController(text: widget.profile.preferredArea ?? '');

    _selectedBloodGroup = widget.profile.bloodGroup;
    _selectedDistrict = _districts.contains(widget.profile.district)
        ? widget.profile.district
        : 'Dhaka';
    _willingToBeContacted = widget.profile.willingToBeContacted;
    _hasNotDonatedBefore = widget.profile.hasNotDonatedBefore;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _areaController.dispose();
    _preferredAreaController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final area = _areaController.text.trim();

    if (name.isEmpty || phone.isEmpty || area.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in your name, phone number, and area.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    String? lastDonationStr;
    if (_hasNotDonatedBefore) {
      lastDonationStr = null;
    } else if (_lastDonationDate != null) {
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      lastDonationStr =
          '${_lastDonationDate!.day} ${months[_lastDonationDate!.month - 1]} ${_lastDonationDate!.year}';
    } else {
      lastDonationStr = widget.profile.lastDonationDate;
    }

    BloodStateController().updateDonorProfile(
      fullName: name,
      phone: phone,
      district: _selectedDistrict,
      area: area,
      bloodGroup: _selectedBloodGroup,
      willingToBeContacted: _willingToBeContacted,
      lastDonationDate: lastDonationStr,
      lastDonatedAt: _hasNotDonatedBefore ? null : _lastDonationDate,
      hasNotDonatedBefore: _hasNotDonatedBefore,
      preferredArea: _preferredAreaController.text.trim().isNotEmpty
          ? _preferredAreaController.text.trim()
          : null,
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.90,
      ),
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
      child: Material(
        color: Colors.transparent,
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag Handle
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

                // Title Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Update Donor Profile',
                            style: AppTypography.titleLarge.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Keep your blood group and readiness status accurate.',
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

              const SizedBox(height: AppSpacing.lg),

              // Full Name
              Text(
                'Full Name *',
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'Enter your full name',
                  prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Phone Number
              Text(
                'Phone Number *',
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  hintText: '+880 1XXX-XXXXXX',
                  prefixIcon: Icon(Icons.phone_outlined, size: 20),
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Blood Group Selector
              Text(
                'Blood Group *',
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _bloodGroups.map((group) {
                  final isSelected = _selectedBloodGroup == group;
                  return ChoiceChip(
                    label: Text(
                      group,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isSelected ? Colors.white : AppColors.navy,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.bloodRed,
                    backgroundColor: AppColors.surfaceVariant,
                    onSelected: (_) =>
                        setState(() => _selectedBloodGroup = group),
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.md),

              // District & Area
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'District *',
                          style: AppTypography.labelMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedDistrict,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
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
                            if (val != null) {
                              setState(() => _selectedDistrict = val);
                            }
                          },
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
                          'Area / Thana *',
                          style: AppTypography.labelMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        TextFormField(
                          controller: _areaController,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Dhanmondi',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // Last Donation Date & 90-Day Recovery Tracker
              Text(
                'Last Blood Donation Date',
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              CheckboxListTile(
                value: _hasNotDonatedBefore,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                title: const Text(
                  'First-time voluntary donor (Never donated before)',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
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
                          widget.profile.effectiveLastDonationDate ??
                          DateTime.now().subtract(const Duration(days: 95)),
                      firstDate: DateTime(2015),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() => _lastDonationDate = picked);
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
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
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _lastDonationDate != null
                                ? '${_lastDonationDate!.day}/${_lastDonationDate!.month}/${_lastDonationDate!.year}'
                                : (widget.profile.lastDonationDate ??
                                      'Tap to select last donation date'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: AppSpacing.md),

              // Availability Switch Card
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _willingToBeContacted
                        ? AppColors.secondary.withValues(alpha: 0.3)
                        : AppColors.borderSubtle,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _willingToBeContacted
                            ? AppColors.secondaryContainer
                            : AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _willingToBeContacted
                            ? Icons.volunteer_activism_rounded
                            : Icons.pause_circle_outline_rounded,
                        color: _willingToBeContacted
                            ? AppColors.secondary
                            : AppColors.textSecondary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _willingToBeContacted
                                ? 'Available for Urgent Requests'
                                : 'Temporarily Unavailable',
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _willingToBeContacted
                                ? 'Requesters can see you as an active voluntary donor.'
                                : 'You will not appear in urgent search results.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _willingToBeContacted,
                      activeTrackColor: AppColors.secondary,
                      onChanged: (val) =>
                          setState(() => _willingToBeContacted = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _handleSave,
                  icon: const Icon(Icons.check_circle_rounded, size: 20),
                  label: const Text(
                    'Save Changes',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.bloodRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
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
