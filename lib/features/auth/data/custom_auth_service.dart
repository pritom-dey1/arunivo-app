import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../core/config/supabase_config.dart';
import '../domain/models/auth_user.dart';

class AuthApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isUnverified;
  final String? userId;
  final String? maskedEmail;
  final int? retryAfterSeconds;
  final int? remainingAttempts;
  final bool emailDeliveryFailed;

  const AuthApiException(
    this.message, {
    this.statusCode,
    this.isUnverified = false,
    this.userId,
    this.maskedEmail,
    this.retryAfterSeconds,
    this.remainingAttempts,
    this.emailDeliveryFailed = false,
  });

  @override
  String toString() => message;
}

class SignUpResult {
  final bool success;
  final String message;
  final String userId;
  final String maskedEmail;
  final int resendCooldownSeconds;
  final bool emailDeliveryFailed;
  final String? smtpError;

  const SignUpResult({
    required this.success,
    required this.message,
    required this.userId,
    required this.maskedEmail,
    this.resendCooldownSeconds = 60,
    this.emailDeliveryFailed = false,
    this.smtpError,
  });
}

class AuthTokensResult {
  final String accessToken;
  final String refreshToken;
  final DateTime accessExpiresAt;
  final AuthUser user;

  const AuthTokensResult({
    required this.accessToken,
    required this.refreshToken,
    required this.accessExpiresAt,
    required this.user,
  });
}

class RefreshTokensResult {
  final String accessToken;
  final String refreshToken;
  final DateTime accessExpiresAt;

  const RefreshTokensResult({
    required this.accessToken,
    required this.refreshToken,
    required this.accessExpiresAt,
  });
}

class PasswordResetOtpResult {
  final bool success;
  final String message;
  final String maskedEmail;
  final int resendCooldownSeconds;

  const PasswordResetOtpResult({
    required this.success,
    required this.message,
    required this.maskedEmail,
    this.resendCooldownSeconds = 60,
  });
}

class CustomAuthService {
  final http.Client _httpClient;
  final String _baseUrl;
  final String _publishableKey;

  CustomAuthService({
    http.Client? httpClient,
    String? baseUrl,
    String? publishableKey,
  })  : _httpClient = httpClient ?? http.Client(),
        _baseUrl = baseUrl ?? SupabaseConfig.url,
        _publishableKey = publishableKey ?? SupabaseConfig.publishableKey;

  Map<String, String> _buildHeaders({String? bearerToken}) {
    return {
      'Content-Type': 'application/json',
      'apikey': _publishableKey,
      if (bearerToken != null && bearerToken.isNotEmpty)
        'Authorization': 'Bearer $bearerToken',
    };
  }

  Uri _functionUri(String functionName) {
    return Uri.parse('$_baseUrl/functions/v1/$functionName');
  }

  Future<Map<String, dynamic>> _sendRequest(
    String functionName, {
    String method = 'POST',
    Map<String, dynamic>? body,
    String? bearerToken,
  }) async {
    final uri = _functionUri(functionName);
    final headers = _buildHeaders(bearerToken: bearerToken);

    try {
      http.Response response;
      if (method == 'POST') {
        response = await _httpClient
            .post(
              uri,
              headers: headers,
              body: body != null ? jsonEncode(body) : null,
            )
            .timeout(const Duration(seconds: 15));
      } else {
        response = await _httpClient
            .get(uri, headers: headers)
            .timeout(const Duration(seconds: 15));
      }

      Map<String, dynamic> data = {};
      try {
        if (response.body.isNotEmpty) {
          data = jsonDecode(response.body) as Map<String, dynamic>;
        }
      } catch (_) {
        data = {'error': response.body};
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }

      final errorMsg = data['error'] as String? ??
          data['message'] as String? ??
          'Request failed with status ${response.statusCode}';

      throw AuthApiException(
        errorMsg,
        statusCode: response.statusCode,
        isUnverified: data['unverified'] == true,
        userId: data['user_id'] as String?,
        maskedEmail: data['email_masked'] as String?,
        retryAfterSeconds: data['retry_after_seconds'] as int?,
        remainingAttempts: data['remaining_attempts'] as int?,
      );
    } on SocketException {
      throw const AuthApiException(
        'Unable to connect to Arunivo servers. Please check your internet connection.',
      );
    } on http.ClientException {
      throw const AuthApiException(
        'Unable to connect to Arunivo servers. Please check your internet connection and try again.',
      );
    } on TimeoutException {
      throw const AuthApiException(
        'Connection timed out. Please try again.',
      );
    } on AuthApiException {
      rethrow;
    } catch (_) {
      throw const AuthApiException(
        'Something went wrong while communicating with the server. Please try again.',
      );
    }
  }

  /// Registers a new pending account and triggers OTP verification.
  Future<SignUpResult> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    required bool termsAccepted,
  }) async {
    final data = await _sendRequest(
      'auth-signup',
      body: {
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'password': password,
        'role': role.name,
        'terms_accepted': termsAccepted,
      },
    );

    return SignUpResult(
      success: true,
      message: data['message'] as String? ?? 'Verification code sent.',
      userId: data['user_id'] as String? ?? '',
      maskedEmail: data['email_masked'] as String? ?? email,
      resendCooldownSeconds: data['resend_cooldown_seconds'] as int? ?? 60,
      emailDeliveryFailed: data['email_delivery_failed'] == true,
      smtpError: data['smtp_error'] as String?,
    );
  }

  /// Verifies a 6-digit OTP code to activate account and receive tokens.
  Future<AuthTokensResult> verifySignUp({
    required String userId,
    required String otpCode,
  }) async {
    final data = await _sendRequest(
      'auth-verify-signup',
      body: {
        'user_id': userId,
        'otp_code': otpCode,
      },
    );

    final userMap = data['user'] as Map<String, dynamic>? ?? {};
    final user = AuthUser.fromMap(userMap);

    return AuthTokensResult(
      accessToken: data['access_token'] as String? ?? '',
      refreshToken: data['refresh_token'] as String? ?? '',
      accessExpiresAt: DateTime.tryParse(data['access_expires_at'] as String? ?? '') ??
          DateTime.now().add(const Duration(minutes: 15)),
      user: user,
    );
  }

  /// Requests a new 6-digit OTP for a pending account.
  Future<SignUpResult> resendSignUpOtp({required String userId}) async {
    final data = await _sendRequest(
      'auth-resend-signup-otp',
      body: {'user_id': userId},
    );

    return SignUpResult(
      success: true,
      message: data['message'] as String? ?? 'New verification code sent.',
      userId: userId,
      maskedEmail: data['email_masked'] as String? ?? '',
      resendCooldownSeconds: data['resend_cooldown_seconds'] as int? ?? 60,
      emailDeliveryFailed: data['email_delivery_failed'] == true,
      smtpError: data['smtp_error'] as String?,
    );
  }

  /// Signs in with email and password.
  Future<AuthTokensResult> signIn({
    required String email,
    required String password,
  }) async {
    final data = await _sendRequest(
      'auth-login',
      body: {
        'email': email,
        'password': password,
      },
    );

    if (data['unverified'] == true) {
      throw AuthApiException(
        data['message'] as String? ?? 'Email address is not verified.',
        isUnverified: true,
        userId: data['user_id'] as String?,
        maskedEmail: data['email_masked'] as String?,
        retryAfterSeconds: data['resend_cooldown_seconds'] as int? ?? 60,
        emailDeliveryFailed: data['email_delivery_failed'] == true,
      );
    }

    final userMap = data['user'] as Map<String, dynamic>? ?? {};
    final user = AuthUser.fromMap(userMap);

    return AuthTokensResult(
      accessToken: data['access_token'] as String? ?? '',
      refreshToken: data['refresh_token'] as String? ?? '',
      accessExpiresAt: DateTime.tryParse(data['access_expires_at'] as String? ?? '') ??
          DateTime.now().add(const Duration(minutes: 15)),
      user: user,
    );
  }

  /// Rotates tokens using a valid refresh token.
  Future<RefreshTokensResult> refreshTokens({
    required String refreshToken,
  }) async {
    final data = await _sendRequest(
      'auth-refresh',
      body: {'refresh_token': refreshToken},
    );

    return RefreshTokensResult(
      accessToken: data['access_token'] as String? ?? '',
      refreshToken: data['refresh_token'] as String? ?? '',
      accessExpiresAt: DateTime.tryParse(data['access_expires_at'] as String? ?? '') ??
          DateTime.now().add(const Duration(minutes: 15)),
    );
  }

  /// Fetches current authenticated user data.
  Future<AuthUser> getMe({required String accessToken}) async {
    final data = await _sendRequest(
      'auth-me',
      method: 'GET',
      bearerToken: accessToken,
    );

    final userMap = data['user'] as Map<String, dynamic>? ?? {};
    return AuthUser.fromMap(userMap);
  }

  /// Updates profile details in the database via the auth-update-profile Edge Function.
  Future<AuthUser> updateProfile({
    required String accessToken,
    String? fullName,
    String? displayName,
    String? phone,
    int? age,
    String? gender,
    String? bloodGroup,
    String? district,
    String? area,
    String? avatarUrl,
  }) async {
    final body = <String, dynamic>{};
    if (fullName != null) body['full_name'] = fullName;
    if (displayName != null) body['display_name'] = displayName;
    if (phone != null) body['phone'] = phone;
    if (age != null) body['age'] = age;
    if (gender != null) body['gender'] = gender;
    if (bloodGroup != null) body['blood_group'] = bloodGroup;
    if (district != null) body['district'] = district;
    if (area != null) body['area'] = area;
    if (avatarUrl != null) body['avatar_url'] = avatarUrl;

    final data = await _sendRequest(
      'auth-update-profile',
      method: 'POST',
      body: body,
      bearerToken: accessToken,
    );

    final userMap = data['user'] as Map<String, dynamic>? ?? {};
    return AuthUser.fromMap(userMap);
  }

  /// Revokes custom session on server.
  Future<void> signOut({
    String? accessToken,
    String? refreshToken,
  }) async {
    try {
      await _sendRequest(
        'auth-logout',
        body: refreshToken != null ? {'refresh_token': refreshToken} : null,
        bearerToken: accessToken,
      );
    } catch (_) {
      // Logout errors should not block local session deletion
    }
  }

  /// Step 1 of Forgot Password: Sends a 6-digit recovery OTP to the user's email.
  Future<PasswordResetOtpResult> sendPasswordResetOtp({
    required String email,
  }) async {
    final data = await _sendRequest(
      'auth-password-reset',
      body: {
        'action': 'send_otp',
        'email': email,
      },
    );

    return PasswordResetOtpResult(
      success: true,
      message: data['message'] as String? ?? 'Recovery OTP sent to your email.',
      maskedEmail: data['email_masked'] as String? ?? email,
      resendCooldownSeconds: data['resend_cooldown_seconds'] as int? ?? 60,
    );
  }

  /// Step 2 of Forgot Password: Verifies the 6-digit recovery OTP and returns a short-lived reset token.
  Future<String> verifyPasswordResetOtp({
    required String email,
    required String otpCode,
  }) async {
    final data = await _sendRequest(
      'auth-password-reset',
      body: {
        'action': 'verify_otp',
        'email': email,
        'otp_code': otpCode,
      },
    );

    return data['reset_token'] as String? ?? '';
  }

  /// Step 3 of Forgot Password: Updates the password in the database using the verified reset token.
  Future<String> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  }) async {
    final data = await _sendRequest(
      'auth-password-reset',
      body: {
        'action': 'reset_password',
        'email': email,
        'reset_token': resetToken,
        'new_password': newPassword,
      },
    );

    return data['message'] as String? ??
        'Your password has been updated successfully.';
  }
}
