import 'package:flutter/material.dart';

/// Presentation state controller managing the active patient profile,
/// personal details, contact info, and avatar image.
class UserProfileController extends ChangeNotifier {
  static final UserProfileController _instance =
      UserProfileController._internal();
  factory UserProfileController() => _instance;

  UserProfileController._internal();

  String _fullName = 'Reze Chowdhury';
  String _nickName = 'Reze';
  int _age = 24;
  String _gender = 'Female';
  String _bloodGroup = 'O+';
  String _phone = '+880 1812-345678';
  String _email = 'reze.chowdhury@arunivo.health';
  String _district = 'Dhaka';
  String _area = 'Banani';
  String _avatarPath = 'assets/images/patient_avatar.jpg';
  bool _hasAvatar = true;

  String get fullName => _fullName;
  String get nickName => _nickName;
  int get age => _age;
  String get gender => _gender;
  String get bloodGroup => _bloodGroup;
  String get phone => _phone;
  String get email => _email;
  String get district => _district;
  String get area => _area;
  String get avatarPath => _avatarPath;
  bool get hasAvatar => _hasAvatar;
  String get initials {
    final parts = _fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'JD';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void updateProfile({
    String? fullName,
    String? nickName,
    int? age,
    String? gender,
    String? bloodGroup,
    String? phone,
    String? email,
    String? district,
    String? area,
  }) {
    if (fullName != null) _fullName = fullName;
    if (nickName != null) _nickName = nickName;
    if (age != null) _age = age;
    if (gender != null) _gender = gender;
    if (bloodGroup != null) _bloodGroup = bloodGroup;
    if (phone != null) _phone = phone;
    if (email != null) _email = email;
    if (district != null) _district = district;
    if (area != null) _area = area;
    notifyListeners();
  }

  void updateAvatar(String? path) {
    if (path == null) {
      _hasAvatar = false;
    } else {
      _avatarPath = path;
      _hasAvatar = true;
    }
    notifyListeners();
  }

  void resetDemoProfile() {
    _fullName = 'Reze Chowdhury';
    _nickName = 'Reze';
    _age = 24;
    _gender = 'Female';
    _bloodGroup = 'O+';
    _phone = '+880 1812-345678';
    _email = 'reze.chowdhury@arunivo.health';
    _district = 'Dhaka';
    _area = 'Banani';
    _avatarPath = 'assets/images/patient_avatar.jpg';
    _hasAvatar = true;
    notifyListeners();
  }
}
