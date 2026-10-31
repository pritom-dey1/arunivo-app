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

class AuthSessionStorage {
  final FlutterSecureStorage _storage;

  static const String _keyAccessToken = 'arunivo_access_token';
  static const String _keyRefreshToken = 'arunivo_refresh_token';
  static const String _keyAccessExpiresAt = 'arunivo_access_expires_at';
  static const String _keyUserData = 'arunivo_user_data';
  static const String _keyRememberMe = 'arunivo_remember_me';
  static const String _keyRememberedEmail = 'arunivo_remembered_email';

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
          .timeout(const Duration(milliseconds: 500));
      final refreshToken = await _storage
          .read(key: _keyRefreshToken)
          .timeout(const Duration(milliseconds: 500));
      final expiresStr = await _storage
          .read(key: _keyAccessExpiresAt)
          .timeout(const Duration(milliseconds: 500));
      final userJson = await _storage
          .read(key: _keyUserData)
          .timeout(const Duration(milliseconds: 500));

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

  Future<void> clearSession() async {
    if (isTestEnvironment) {
      _testMemoryStorage.clear();
      return;
    }
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
    await _storage.delete(key: _keyAccessExpiresAt);
    await _storage.delete(key: _keyUserData);
  }
}
