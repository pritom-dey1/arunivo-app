import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/data/custom_auth_service.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/user_profile_controller.dart';

/// Modal bottom sheet allowing the user to update personal details:
/// Full Name, Display Name, Age, Gender, Blood Group, District, Area, and Phone.
class ProfileEditSheet extends StatefulWidget {
  const ProfileEditSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ProfileEditSheet(),
    );
  }

  @override
  State<ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends State<ProfileEditSheet> {
  final _controller = UserProfileController();

  late final TextEditingController _fullNameController;
  late final TextEditingController _nickNameController;
  late final TextEditingController _ageController;
  late final TextEditingController _phoneController;
  late final TextEditingController _areaController;

  late String _selectedGender;
  late String _selectedBloodGroup;
  late String _selectedDistrict;

  bool _isSaving = false;

  final List<String> _districts = const [
    'Dhaka',
    'Chattogram',
    'Sylhet',
    'Rajshahi',
    'Khulna',
    'Barishal',
    'Rangpur',
    'Mymensingh',
    'Cumilla',
  ];

  final List<String> _genders = const ['Female', 'Male', 'Other'];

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

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: _controller.fullName);
    _nickNameController = TextEditingController(text: _controller.nickName);
    _ageController = TextEditingController(
      text: _controller.age > 0 ? '${_controller.age}' : '',
    );
    _phoneController = TextEditingController(text: _controller.phone);
    _areaController = TextEditingController(text: _controller.area);

    _selectedGender = _genders.contains(_controller.gender)
        ? _controller.gender
        : 'Male';
    _selectedBloodGroup = _bloodGroups.contains(_controller.bloodGroup)
        ? _controller.bloodGroup
        : 'O+';
    _selectedDistrict = _districts.contains(_controller.district)
        ? _controller.district
        : 'Dhaka';
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _nickNameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final name = _fullNameController.text.trim();
    final nick = _nickNameController.text.trim();
    final ageParsed = int.tryParse(_ageController.text.trim());
    final phone = _phoneController.text.trim();
    final area = _areaController.text.trim();

    if (name.isEmpty) {
      _showError('Please enter your full name.');
      return;
    }
    if (ageParsed == null || ageParsed < 1 || ageParsed > 120) {
      _showError('Please enter a valid age (1-120).');
      return;
    }
    if (phone.isEmpty) {
      _showError('Please enter a valid phone number.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (AuthController.instance.isAuthenticated) {
        await AuthController.instance.updateProfile(
          fullName: name,
          displayName: nick.isNotEmpty ? nick : null,
          phone: phone,
          age: ageParsed,
          gender: _selectedGender,
          bloodGroup: _selectedBloodGroup,
          district: _selectedDistrict,
          area: area.isNotEmpty ? area : null,
        );
      }

      // Keep local presentation controller state in sync
      _controller.updateProfile(
        fullName: name,
        nickName: nick.isNotEmpty ? nick : name.split(' ').first,
        age: ageParsed,
        gender: _selectedGender,
        bloodGroup: _selectedBloodGroup,
        phone: phone,
        district: _selectedDistrict,
        area: area.isNotEmpty ? area : 'Main Area',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully.'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _showError(
        e is AuthApiException
            ? e.message
            : 'Unable to update profile. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
        MediaQuery.paddingOf(context).bottom +
            (bottomInset > 0 ? bottomInset + 12 : AppSpacing.lg),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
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
                          'Edit Profile Information',
                          style: AppTypography.titleLarge.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Update your name, age, gender, and location.',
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

              // Full Name Field
              _buildFieldLabel('Full Name *'),
              TextFormField(
                controller: _fullNameController,
                decoration: InputDecoration(
                  hintText: 'e.g. Full Name',
                  prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Nickname / Display Name
              _buildFieldLabel('Display Name (Short Name)'),
              TextFormField(
                controller: _nickNameController,
                decoration: InputDecoration(
                  hintText: 'e.g. Display Name',
                  prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Age & Gender Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('Age (Years) *'),
                        TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '24',
                            prefixIcon: const Icon(Icons.cake_outlined, size: 20),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('Gender *'),
                        Wrap(
                          spacing: 6,
                          children: _genders.map((g) {
                            final isSelected = _selectedGender == g;
                            return ChoiceChip(
                              label: Text(g),
                              selected: isSelected,
                              selectedColor: AppColors.primaryContainer,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.navy,
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedGender = g),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // Blood Group
              _buildFieldLabel('Blood Group'),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _bloodGroups.map((group) {
                  final isSelected = _selectedBloodGroup == group;
                  return ChoiceChip(
                    label: Text(group),
                    selected: isSelected,
                    selectedColor: AppColors.bloodRedContainer,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: isSelected ? AppColors.bloodRed : AppColors.navy,
                    ),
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
                        _buildFieldLabel('District *'),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedDistrict,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                          ),
                          items: _districts.map((d) {
                            return DropdownMenuItem(value: d, child: Text(d));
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
                        _buildFieldLabel('Area / Thana *'),
                        TextFormField(
                          controller: _areaController,
                          decoration: InputDecoration(
                            hintText: 'e.g. Banani',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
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

              // Phone Number
              _buildFieldLabel('Contact Phone Number *'),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: '+880 1812-345678',
                  prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Save Changes Action Button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _handleSave,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_rounded, size: 18),
                  label: Text(
                    _isSaving ? 'Saving...' : 'Save Changes',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: AppTypography.labelMedium.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.navy,
        ),
      ),
    );
  }
}
