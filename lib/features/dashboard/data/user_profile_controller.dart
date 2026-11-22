import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../auth/data/auth_session_storage.dart';
import '../../auth/presentation/controllers/auth_controller.dart';

/// Presentation state controller managing the active patient profile,
/// personal details, contact info, and avatar image.
class UserProfileController extends ChangeNotifier {
  static final UserProfileController _instance =
      UserProfileController._internal();
  factory UserProfileController() => _instance;

  UserProfileController._internal() {
    _syncWithCurrentUser();
    AuthController.instance.addListener(_syncWithCurrentUser);
  }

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
  Uint8List? _avatarBytes;
  String? _avatarUrl;
  bool _hasAvatar = true;
  bool _hasCustomAvatar = false;
  bool _hasCustomProfile = false;

  void _syncWithCurrentUser() {
    final user = AuthController.instance.currentUser;
    if (user != null && user.fullName.trim().isNotEmpty) {
      _fullName = user.fullName.trim();
      final parts = _fullName.split(RegExp(r'\s+'));
      if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
        _nickName = user.displayName!.trim();
      } else {
        _nickName = parts.isNotEmpty ? parts.first : _fullName;
      }
      if (user.age != null && user.age! > 0) _age = user.age!;
      if (user.gender != null && user.gender!.trim().isNotEmpty) {
        _gender = user.gender!.trim();
      }
      if (user.bloodGroup != null && user.bloodGroup!.trim().isNotEmpty) {
        _bloodGroup = user.bloodGroup!.trim();
      }
      if (user.district != null && user.district!.trim().isNotEmpty) {
        _district = user.district!.trim();
      }
      if (user.area != null && user.area!.trim().isNotEmpty) {
        _area = user.area!.trim();
      }
      if (user.email.isNotEmpty) _email = user.email;
      if (user.phone.isNotEmpty) _phone = user.phone;
      if (user.avatarUrl != null && user.avatarUrl!.isNotEmpty) {
        _avatarUrl = user.avatarUrl;
        _hasAvatar = true;
        _hasCustomAvatar = true;
      } else {
        // If a registered user has not uploaded a photo, show their initials, never another user's avatar
        _avatarUrl = null;
        _avatarBytes = null;
        _hasAvatar = false;
        _hasCustomAvatar = false;
      }
      notifyListeners();
    }
  }

  String get fullName => _fullName;
  String get nickName => _nickName;
  String get displayName => (_fullName.isNotEmpty && _fullName != 'Reze Chowdhury') ? _fullName : _nickName;
  int get age => _age;
  String get gender => _gender;
  String get bloodGroup => _bloodGroup;
  String get phone => _phone;
  String get email => _email;
  String get district => _district;
  String get area => _area;
  String get avatarPath => _avatarPath;
  Uint8List? get avatarBytes => _avatarBytes;
  String? get avatarUrl => _avatarUrl;
  bool get hasAvatar => _hasAvatar;
  bool get hasCustomAvatar => _hasCustomAvatar;
  bool get hasCustomProfile => _hasCustomProfile;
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
    _hasCustomProfile = true;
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

    // Persist profile changes to custom_auth.app_users when authenticated
    if (AuthController.instance.currentUser != null) {
      unawaited(
        AuthController.instance
            .updateProfile(
              fullName: fullName,
              displayName: nickName,
              phone: phone,
              age: age,
              gender: gender,
              bloodGroup: bloodGroup,
              district: district,
              area: area,
            )
            .catchError((_) => AuthController.instance.currentUser!),
      );
    }
  }

  void updateAvatar(String? path) {
    _hasCustomAvatar = true;
    _avatarBytes = null;
    _avatarUrl = null;
    const AuthSessionStorage().clearAvatarUrl();
    if (path == null) {
      _hasAvatar = false;
    } else {
      _avatarPath = path;
      _hasAvatar = true;
    }
    notifyListeners();
  }

  void updateAvatarBytes(Uint8List? bytes, {String? remoteUrl}) {
    _hasCustomAvatar = true;
    if (bytes == null && (remoteUrl == null || remoteUrl.isEmpty)) {
      _avatarBytes = null;
      _avatarUrl = null;
      _hasAvatar = false;
      const AuthSessionStorage().clearAvatarUrl();
    } else {
      _avatarBytes = bytes;
      if (remoteUrl != null && remoteUrl.isNotEmpty) {
        _avatarUrl = remoteUrl;
        const AuthSessionStorage().saveAvatarUrl(remoteUrl);
      }
      _hasAvatar = true;
    }
    notifyListeners();
  }

  void resetDemoProfile() {
    _hasCustomProfile = false;
    _hasCustomAvatar = false;
    _avatarBytes = null;
    _avatarUrl = null;
    const AuthSessionStorage().clearAvatarUrl();
    final user = AuthController.instance.currentUser;
    if (user != null && user.fullName.trim().isNotEmpty) {
      _fullName = user.fullName.trim();
      final parts = _fullName.split(RegExp(r'\s+'));
      _nickName = parts.isNotEmpty ? parts.first : _fullName;
      if (user.email.isNotEmpty) _email = user.email;
      if (user.phone.isNotEmpty) _phone = user.phone;
      _hasAvatar = false;
    } else {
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
    }
    notifyListeners();
  }
}
