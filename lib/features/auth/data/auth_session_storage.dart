import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../domain/models/auth_user.dart';

class AuthSessionData {
  final String accessToken;
  final String refreshToken;
  final DateTime accessExpiresAt;
  final AuthUser user;

  const AuthSessionData({
    required this.accessToken,
    required this.refreshToken,
    required this.accessExpiresAt,
    required this.user,
  });

  bool get isAccessExpired => DateTime.now().isAfter(accessExpiresAt);
}

class PendingOtpState {
  /// Either 'signup_verification' or 'password_reset'
  final String flowType;
  final String? userId;
  final String email;
  final String maskedEmail;
  final DateTime expiresAt;
  final DateTime cooldownEndsAt;
  final bool emailDeliveryFailed;
  final String? resetToken;

  const PendingOtpState({
    required this.flowType,
    this.userId,
    required this.email,
    required this.maskedEmail,
    required this.expiresAt,
    required this.cooldownEndsAt,
    this.emailDeliveryFailed = false,
    this.resetToken,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  int get remainingCooldownSeconds {
    final diff = cooldownEndsAt.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  Map<String, dynamic> toMap() => {
        'flowType': flowType,
        'userId': userId,
        'email': email,
        'maskedEmail': maskedEmail,
        'expiresAt': expiresAt.toIso8601String(),
        'cooldownEndsAt': cooldownEndsAt.toIso8601String(),
        'emailDeliveryFailed': emailDeliveryFailed,
        'resetToken': resetToken,
      };

  factory PendingOtpState.fromMap(Map<String, dynamic> map) {
    return PendingOtpState(
      flowType: map['flowType'] as String? ?? 'signup_verification',
      userId: map['userId'] as String?,
      email: map['email'] as String? ?? '',
      maskedEmail: map['maskedEmail'] as String? ?? '',
      expiresAt: DateTime.tryParse(map['expiresAt'] as String? ?? '') ??
          DateTime.now().subtract(const Duration(minutes: 1)),
      cooldownEndsAt:
          DateTime.tryParse(map['cooldownEndsAt'] as String? ?? '') ??
              DateTime.now(),
      emailDeliveryFailed: map['emailDeliveryFailed'] == true,
      resetToken: map['resetToken'] as String?,
    );
  }
}

class AuthSessionStorage {
  final FlutterSecureStorage _storage;

  static const String _keyAccessToken = 'arunivo_access_token';
  static const String _keyRefreshToken = 'arunivo_refresh_token';
  static const String _keyAccessExpiresAt = 'arunivo_access_expires_at';
  static const String _keyUserData = 'arunivo_user_data';
  static const String _keyRememberMe = 'arunivo_remember_me';
  static const String _keyRememberedEmail = 'arunivo_remembered_email';
  static const String _keyPendingOtpState = 'arunivo_pending_otp_state';
  static const String _keyAvatarUrl = 'arunivo_avatar_url';
  static const String _keyVerifiedBannerSeen = 'arunivo_verified_banner_seen';

  // In-memory backing for test environments where native keychain is unavailable
  static final Map<String, String> _testMemoryStorage = {};

  static bool get isTestEnvironment {
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  const AuthSessionStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required DateTime accessExpiresAt,
    required AuthUser user,
  }) async {
    if (isTestEnvironment) {
      _testMemoryStorage[_keyAccessToken] = accessToken;
      _testMemoryStorage[_keyRefreshToken] = refreshToken;
      _testMemoryStorage[_keyAccessExpiresAt] = accessExpiresAt.toIso8601String();
      _testMemoryStorage[_keyUserData] = jsonEncode(user.toMap());
      return;
    }

    await _storage.write(key: _keyAccessToken, value: accessToken);
    await _storage.write(key: _keyRefreshToken, value: refreshToken);
    await _storage.write(
      key: _keyAccessExpiresAt,
      value: accessExpiresAt.toIso8601String(),
    );
    await _storage.write(
      key: _keyUserData,
      value: jsonEncode(user.toMap()),
    );
  }

  Future<void> updateTokens({
    required String accessToken,
    required String refreshToken,
    required DateTime accessExpiresAt,
  }) async {
    if (isTestEnvironment) {
      _testMemoryStorage[_keyAccessToken] = accessToken;
      _testMemoryStorage[_keyRefreshToken] = refreshToken;
      _testMemoryStorage[_keyAccessExpiresAt] = accessExpiresAt.toIso8601String();
      return;
    }

    await _storage.write(key: _keyAccessToken, value: accessToken);
    await _storage.write(key: _keyRefreshToken, value: refreshToken);
    await _storage.write(
      key: _keyAccessExpiresAt,
      value: accessExpiresAt.toIso8601String(),
    );
  }

  Future<AuthSessionData?> getSession() async {
    try {
      if (isTestEnvironment) {
        final accessToken = _testMemoryStorage[_keyAccessToken];
        final refreshToken = _testMemoryStorage[_keyRefreshToken];
        final expiresStr = _testMemoryStorage[_keyAccessExpiresAt];
        final userJson = _testMemoryStorage[_keyUserData];

        if (accessToken == null ||
            refreshToken == null ||
            expiresStr == null ||
            userJson == null) {
          return null;
        }

        final expiresAt = DateTime.tryParse(expiresStr);
        if (expiresAt == null) return null;

        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        final user = AuthUser.fromMap(userMap);

        return AuthSessionData(
          accessToken: accessToken,
          refreshToken: refreshToken,
          accessExpiresAt: expiresAt,
          user: user,
        );
      }

      final accessToken = await _storage
          .read(key: _keyAccessToken)
          .timeout(const Duration(seconds: 3));
      final refreshToken = await _storage
          .read(key: _keyRefreshToken)
          .timeout(const Duration(seconds: 3));
      final expiresStr = await _storage
          .read(key: _keyAccessExpiresAt)
          .timeout(const Duration(seconds: 3));
      final userJson = await _storage
          .read(key: _keyUserData)
          .timeout(const Duration(seconds: 3));

      if (accessToken == null ||
          refreshToken == null ||
          expiresStr == null ||
          userJson == null) {
        return null;
      }

      final expiresAt = DateTime.tryParse(expiresStr);
      if (expiresAt == null) return null;

      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      final user = AuthUser.fromMap(userMap);

      return AuthSessionData(
        accessToken: accessToken,
        refreshToken: refreshToken,
        accessExpiresAt: expiresAt,
        user: user,
      );
    } catch (_) {
      return null;
    }
  }

  Future<String?> getAccessToken() async {
    if (isTestEnvironment) {
      return _testMemoryStorage[_keyAccessToken];
    }
    return await _storage.read(key: _keyAccessToken);
  }

  Future<String?> getRefreshToken() async {
    if (isTestEnvironment) {
      return _testMemoryStorage[_keyRefreshToken];
    }
    return await _storage.read(key: _keyRefreshToken);
  }

  Future<void> saveRememberMe({
    required bool rememberMe,
    required String email,
  }) async {
    if (isTestEnvironment) {
      _testMemoryStorage[_keyRememberMe] = rememberMe ? 'true' : 'false';
      if (rememberMe && email.isNotEmpty) {
        _testMemoryStorage[_keyRememberedEmail] = email;
      } else {
        _testMemoryStorage.remove(_keyRememberedEmail);
      }
      return;
    }

    await _storage.write(
      key: _keyRememberMe,
      value: rememberMe ? 'true' : 'false',
    );
    if (rememberMe && email.isNotEmpty) {
      await _storage.write(key: _keyRememberedEmail, value: email);
    } else {
      await _storage.delete(key: _keyRememberedEmail);
    }
  }

  Future<Map<String, dynamic>> getRememberMeSettings() async {
    if (isTestEnvironment) {
      final remember = _testMemoryStorage[_keyRememberMe] != 'false';
      final email = _testMemoryStorage[_keyRememberedEmail];
      return {'rememberMe': remember, 'email': email};
    }

    final rememberStr = await _storage.read(key: _keyRememberMe);
    final email = await _storage.read(key: _keyRememberedEmail);
    final remember = rememberStr != 'false';
    return {'rememberMe': remember, 'email': email};
  }

  Future<void> savePendingOtpState(PendingOtpState state) async {
    final encoded = jsonEncode(state.toMap());
    if (isTestEnvironment) {
      _testMemoryStorage[_keyPendingOtpState] = encoded;
      return;
    }
    await _storage.write(key: _keyPendingOtpState, value: encoded);
  }

  Future<PendingOtpState?> getPendingOtpState() async {
    try {
      String? raw;
      if (isTestEnvironment) {
        raw = _testMemoryStorage[_keyPendingOtpState];
      } else {
        raw = await _storage
            .read(key: _keyPendingOtpState)
            .timeout(const Duration(milliseconds: 500));
      }
      if (raw == null || raw.isEmpty) return null;

      final map = jsonDecode(raw) as Map<String, dynamic>;
      final state = PendingOtpState.fromMap(map);
      if (state.isExpired) {
        await clearPendingOtpState();
        return null;
      }
      return state;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearPendingOtpState() async {
    if (isTestEnvironment) {
      _testMemoryStorage.remove(_keyPendingOtpState);
      return;
    }
    await _storage.delete(key: _keyPendingOtpState);
  }

  static String _avatarKeyFor(String? userId) {
    if (userId != null && userId.trim().isNotEmpty) {
      return '${_keyAvatarUrl}_$userId';
    }
    return _keyAvatarUrl;
  }

  Future<void> saveAvatarUrl(String url, {String? userId}) async {
    final key = _avatarKeyFor(userId);
    if (isTestEnvironment) {
      _testMemoryStorage[key] = url;
      _testMemoryStorage[_keyAvatarUrl] = url;
      return;
    }
    await _storage.write(key: key, value: url);
    await _storage.write(key: _keyAvatarUrl, value: url);
  }

  Future<String?> getAvatarUrl({String? userId}) async {
    final key = _avatarKeyFor(userId);
    if (isTestEnvironment) {
      return _testMemoryStorage[key] ?? _testMemoryStorage[_keyAvatarUrl];
    }
    final scoped = await _storage.read(key: key);
    if (scoped != null && scoped.isNotEmpty) return scoped;
    if (userId == null) {
      return await _storage.read(key: _keyAvatarUrl);
    }
    return null;
  }

  Future<void> clearAvatarUrl({String? userId}) async {
    final key = _avatarKeyFor(userId);
    if (isTestEnvironment) {
      _testMemoryStorage.remove(key);
      _testMemoryStorage.remove(_keyAvatarUrl);
      return;
    }
    await _storage.delete(key: key);
    await _storage.delete(key: _keyAvatarUrl);
  }

  Future<bool> hasSeenVerifiedBanner(String userId) async {
    final key = '${_keyVerifiedBannerSeen}_$userId';
    if (isTestEnvironment) {
      return _testMemoryStorage[key] == 'true';
    }
    try {
      final val = await _storage.read(key: key);
      return val == 'true';
    } catch (_) {
      return false;
    }
  }

  Future<void> markVerifiedBannerSeen(String userId) async {
    final key = '${_keyVerifiedBannerSeen}_$userId';
    if (isTestEnvironment) {
      _testMemoryStorage[key] = 'true';
      return;
    }
    try {
      await _storage.write(key: key, value: 'true');
    } catch (_) {}
  }

  Future<void> resetVerifiedBannerSeen(String userId) async {
    final key = '${_keyVerifiedBannerSeen}_$userId';
    if (isTestEnvironment) {
      _testMemoryStorage.remove(key);
      return;
    }
    try {
      await _storage.delete(key: key);
    } catch (_) {}
  }

  Future<void> clearSession({String? userId}) async {
    if (isTestEnvironment) {
      _testMemoryStorage.clear();
      return;
    }
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
    await _storage.delete(key: _keyAccessExpiresAt);
    await _storage.delete(key: _keyUserData);
    await _storage.delete(key: _keyAvatarUrl);
    if (userId != null && userId.trim().isNotEmpty) {
      await _storage.delete(key: '${_keyAvatarUrl}_$userId');
    }
  }
}
