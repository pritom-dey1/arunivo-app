enum UserRole {
  patient,
  doctor;

  static UserRole fromString(String? value) {
    if (value?.toLowerCase() == 'doctor') return UserRole.doctor;
    return UserRole.patient;
  }
}

enum AccountStatus {
  pending,
  active,
  suspended;

  static AccountStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'active':
        return AccountStatus.active;
      case 'suspended':
        return AccountStatus.suspended;
      default:
        return AccountStatus.pending;
    }
  }
}

enum DoctorApprovalStatus {
  pending,
  approved,
  rejected;

  static DoctorApprovalStatus? fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'pending':
        return DoctorApprovalStatus.pending;
      case 'approved':
        return DoctorApprovalStatus.approved;
      case 'rejected':
        return DoctorApprovalStatus.rejected;
      default:
        return null;
    }
  }
}

/// Domain model representing an authenticated Arunivo user.
class AuthUser {
  final String id;
  final String fullName;
  final String? displayName;
  final String email;
  final String phone;
  final int? age;
  final String? gender;
  final String? bloodGroup;
  final String? district;
  final String? area;
  final UserRole role;
  final AccountStatus accountStatus;
  final DoctorApprovalStatus? doctorApprovalStatus;
  final String? avatarUrl;
  final String termsVersion;
  final String privacyPolicyVersion;
  final DateTime? createdAt;

  const AuthUser({
    required this.id,
    required this.fullName,
    this.displayName,
    required this.email,
    required this.phone,
    this.age,
    this.gender,
    this.bloodGroup,
    this.district,
    this.area,
    required this.role,
    required this.accountStatus,
    this.doctorApprovalStatus,
    this.avatarUrl,
    this.termsVersion = '1.0',
    this.privacyPolicyVersion = '1.0',
    this.createdAt,
  });

  bool get isDoctor => role == UserRole.doctor;
  bool get isDoctorApproved =>
      isDoctor && doctorApprovalStatus == DoctorApprovalStatus.approved;
  bool get isDoctorPendingReview =>
      isDoctor && doctorApprovalStatus == DoctorApprovalStatus.pending;

  AuthUser copyWith({
    String? id,
    String? fullName,
    String? displayName,
    String? email,
    String? phone,
    int? age,
    String? gender,
    String? bloodGroup,
    String? district,
    String? area,
    UserRole? role,
    AccountStatus? accountStatus,
    DoctorApprovalStatus? doctorApprovalStatus,
    String? avatarUrl,
    String? termsVersion,
    String? privacyPolicyVersion,
    DateTime? createdAt,
  }) {
    return AuthUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      district: district ?? this.district,
      area: area ?? this.area,
      role: role ?? this.role,
      accountStatus: accountStatus ?? this.accountStatus,
      doctorApprovalStatus: doctorApprovalStatus ?? this.doctorApprovalStatus,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      termsVersion: termsVersion ?? this.termsVersion,
      privacyPolicyVersion: privacyPolicyVersion ?? this.privacyPolicyVersion,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory AuthUser.fromMap(Map<String, dynamic> map) {
    return AuthUser(
      id: map['id'] as String? ?? '',
      fullName: map['full_name'] as String? ?? '',
      displayName: map['display_name'] as String?,
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      age: map['age'] is num ? (map['age'] as num).toInt() : (int.tryParse(map['age']?.toString() ?? '')),
      gender: map['gender'] as String?,
      bloodGroup: map['blood_group'] as String?,
      district: map['district'] as String?,
      area: map['area'] as String?,
      role: UserRole.fromString(map['role'] as String?),
      accountStatus: AccountStatus.fromString(map['account_status'] as String?),
      doctorApprovalStatus:
          DoctorApprovalStatus.fromString(map['doctor_approval_status'] as String?),
      avatarUrl: map['avatar_url'] as String?,
      termsVersion: map['terms_version'] as String? ?? '1.0',
      privacyPolicyVersion: map['privacy_policy_version'] as String? ?? '1.0',
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      if (displayName != null) 'display_name': displayName,
      'email': email,
      'phone': phone,
      if (age != null) 'age': age,
      if (gender != null) 'gender': gender,
      if (bloodGroup != null) 'blood_group': bloodGroup,
      if (district != null) 'district': district,
      if (area != null) 'area': area,
      'role': role.name,
      'account_status': accountStatus.name,
      'doctor_approval_status': doctorApprovalStatus?.name,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'terms_version': termsVersion,
      'privacy_policy_version': privacyPolicyVersion,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
