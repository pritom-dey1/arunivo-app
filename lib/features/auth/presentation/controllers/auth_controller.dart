import 'package:flutter/foundation.dart';
import '../../domain/models/auth_user.dart';
import '../../data/auth_session_storage.dart';
import '../../data/custom_auth_service.dart';

enum AuthStatus {
  initial,
  unauthenticated,
  pendingVerification,
  authenticated,
}

class AuthController extends ChangeNotifier {
  static final AuthController instance = AuthController._internal();

  final CustomAuthService _authService;
  final AuthSessionStorage _sessionStorage;

  AuthController._internal({
    CustomAuthService? authService,
    AuthSessionStorage? sessionStorage,
  })  : _authService = authService ?? CustomAuthService(),
        _sessionStorage = sessionStorage ?? const AuthSessionStorage();

  // Test factory
  @visibleForTesting
  factory AuthController.forTesting({
    required CustomAuthService authService,
    required AuthSessionStorage sessionStorage,
  }) {
    return AuthController._internal(
      authService: authService,
      sessionStorage: sessionStorage,
    );
  }

  AuthStatus _status = AuthStatus.initial;
  AuthUser? _currentUser;
  String? _accessToken;
  String? _refreshToken;

  bool _isLoading = false;
  String? _errorMessage;

  String? _pendingUserId;
  String? _pendingUserEmailMasked;
  int _pendingResendCooldown = 60;
  bool _pendingEmailDeliveryFailed = false;

  AuthStatus get status => _status;
  AuthUser? get currentUser => _currentUser;
  String? get accessToken => _accessToken;
  bool get isAuthenticated => _status == AuthStatus.authenticated && _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String? get pendingUserId => _pendingUserId;
  String? get pendingUserEmailMasked => _pendingUserEmailMasked;
  int get pendingResendCooldown => _pendingResendCooldown;
  bool get pendingEmailDeliveryFailed => _pendingEmailDeliveryFailed;

  /// Verifies stored session and validates status with the server on startup.
  Future<void> initialize() async {
    try {
      final rememberSettings = await _sessionStorage.getRememberMeSettings();
      if (rememberSettings['rememberMe'] == false) {
        await _sessionStorage.clearSession();
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return;
      }

      final session = await _sessionStorage.getSession();
      if (session == null) {
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return;
      }

      // Immediately hydrate cached user and tokens so role and profile are instantly active
      _currentUser = session.user;
      final savedAvatar = (session.user.avatarUrl != null && session.user.avatarUrl!.isNotEmpty)
          ? session.user.avatarUrl
          : await _sessionStorage.getAvatarUrl(userId: session.user.id);
      if (savedAvatar != null && savedAvatar.isNotEmpty) {
        _currentUser = _currentUser!.copyWith(avatarUrl: savedAvatar);
      }
      _accessToken = session.accessToken;
      _refreshToken = session.refreshToken;
      _status = AuthStatus.authenticated;
      notifyListeners();

      String token = session.accessToken;

      // Refresh if access token is expired
      if (session.isAccessExpired) {
        try {
          final refreshed = await _authService.refreshTokens(
            refreshToken: session.refreshToken,
          );
          token = refreshed.accessToken;
          _refreshToken = refreshed.refreshToken;
          await _sessionStorage.updateTokens(
            accessToken: refreshed.accessToken,
            refreshToken: refreshed.refreshToken,
            accessExpiresAt: refreshed.accessExpiresAt,
          );
        } catch (_) {
          await _sessionStorage.clearSession(userId: _currentUser?.id);
          _status = AuthStatus.unauthenticated;
          notifyListeners();
          return;
        }
      }

      // Validate session with auth-me on the server
      try {
        final serverUser = await _authService.getMe(accessToken: token);
        final userAvatar = (serverUser.avatarUrl != null && serverUser.avatarUrl!.isNotEmpty)
            ? serverUser.avatarUrl
            : await _sessionStorage.getAvatarUrl(userId: serverUser.id);
        _currentUser = serverUser.copyWith(avatarUrl: userAvatar);
        _accessToken = token;
        _status = AuthStatus.authenticated;
      } catch (_) {
        // If server reports revoked / invalid, sign out
        await _sessionStorage.clearSession(userId: _currentUser?.id);
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    } finally {
      notifyListeners();
    }
  }

  /// Registers user and transitions to OTP verification.
  Future<SignUpResult> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    required bool termsAccepted,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _authService.signUp(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        role: role,
        termsAccepted: termsAccepted,
      );

      _pendingUserId = result.userId;
      _pendingUserEmailMasked = result.maskedEmail;
      _pendingResendCooldown = result.resendCooldownSeconds;
      _pendingEmailDeliveryFailed = result.emailDeliveryFailed;
      _status = AuthStatus.pendingVerification;

      return result;
    } on AuthApiException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Verifies 6-digit OTP code to complete registration and enter app.
  Future<void> verifyOtp(String otpCode) async {
    final userId = _pendingUserId;
    if (userId == null) {
      throw const AuthApiException('No pending verification found. Please register again.');
    }

    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _authService.verifySignUp(
        userId: userId,
        otpCode: otpCode,
      );

      await _sessionStorage.saveSession(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
        accessExpiresAt: result.accessExpiresAt,
        user: result.user,
      );

      _currentUser = result.user;
      _accessToken = result.accessToken;
      _refreshToken = result.refreshToken;
      _pendingUserId = null;
      _pendingUserEmailMasked = null;
      _status = AuthStatus.authenticated;
    } on AuthApiException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Resends verification code for the pending account.
  Future<SignUpResult> resendOtp() async {
    final userId = _pendingUserId;
    if (userId == null) {
      throw const AuthApiException('No pending verification found. Please register again.');
    }

    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _authService.resendSignUpOtp(userId: userId);
      _pendingResendCooldown = result.resendCooldownSeconds;
      _pendingEmailDeliveryFailed = result.emailDeliveryFailed;
      return result;
    } on AuthApiException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Signs in user with email and password.
  Future<void> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _authService.signIn(
        email: email,
        password: password,
      );

      await _sessionStorage.saveSession(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
        accessExpiresAt: result.accessExpiresAt,
        user: result.user,
      );

      await _sessionStorage.saveRememberMe(
        rememberMe: rememberMe,
        email: email,
      );

      _currentUser = result.user;
      _accessToken = result.accessToken;
      _refreshToken = result.refreshToken;
      _status = AuthStatus.authenticated;
    } on AuthApiException catch (e) {
      if (e.isUnverified && e.userId != null) {
        _pendingUserId = e.userId;
        _pendingUserEmailMasked = e.maskedEmail ?? email;
        _pendingResendCooldown = e.retryAfterSeconds ?? 60;
        _pendingEmailDeliveryFailed = e.emailDeliveryFailed;
        _status = AuthStatus.pendingVerification;
      }
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Signs out and revokes active session on the backend.
  Future<void> signOut() async {
    _setLoading(true);
    final userId = _currentUser?.id;
    try {
      await _authService.signOut(
        accessToken: _accessToken,
        refreshToken: _refreshToken,
      );
    } finally {
      await _sessionStorage.clearSession(userId: userId);
      await _sessionStorage.clearPendingOtpState();
      await _sessionStorage.clearAvatarUrl(userId: userId);
      _currentUser = null;
      _accessToken = null;
      _refreshToken = null;
      _status = AuthStatus.unauthenticated;
      _setLoading(false);
    }
  }

  /// Sends a 6-digit password recovery OTP to the user's email address.
  Future<PasswordResetOtpResult> sendPasswordResetOtp({
    required String email,
  }) async {
    return _authService.sendPasswordResetOtp(email: email);
  }

  /// Verifies the 6-digit recovery OTP and returns a short-lived reset token.
  Future<String> verifyPasswordResetOtp({
    required String email,
    required String otpCode,
  }) async {
    return _authService.verifyPasswordResetOtp(
      email: email,
      otpCode: otpCode,
    );
  }

  /// Resets the user's password in the database using the verified reset token.
  Future<String> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  }) async {
    return _authService.resetPassword(
      email: email,
      resetToken: resetToken,
      newPassword: newPassword,
    );
  }

  void setPendingVerification({
    required String userId,
    required String maskedEmail,
    int cooldownSeconds = 60,
  }) {
    _pendingUserId = userId;
    _pendingUserEmailMasked = maskedEmail;
    _pendingResendCooldown = cooldownSeconds;
    _status = AuthStatus.pendingVerification;
    notifyListeners();
  }

  void clearPendingVerification() {
    _pendingUserId = null;
    _pendingUserEmailMasked = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Updates profile details in the database and persists them in the active session.
  Future<AuthUser> updateProfile({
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
    final token = _accessToken;
    if (token == null || token.isEmpty) {
      throw const AuthApiException('No active authentication session found.');
    }

    _setLoading(true);
    _errorMessage = null;

    try {
      final updatedUser = await _authService.updateProfile(
        accessToken: token,
        fullName: fullName,
        displayName: displayName,
        phone: phone,
        age: age,
        gender: gender,
        bloodGroup: bloodGroup,
        district: district,
        area: area,
        avatarUrl: avatarUrl,
      );

      _currentUser = updatedUser;

      final session = await _sessionStorage.getSession();
      if (session != null) {
        await _sessionStorage.saveSession(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
          accessExpiresAt: session.accessExpiresAt,
          user: updatedUser,
        );
      }

      if (avatarUrl != null && avatarUrl.isNotEmpty) {
        await _sessionStorage.saveAvatarUrl(avatarUrl);
      }

      notifyListeners();
      return updatedUser;
    } on AuthApiException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } catch (e) {
      _errorMessage = 'Failed to update profile. Please try again.';
      throw AuthApiException(_errorMessage!);
    } finally {
      _setLoading(false);
    }
  }

  /// Updates and persists the current user's profile avatar URL in database and storage.
  Future<void> updateCurrentUserAvatar(String avatarUrl) async {
    final userId = _currentUser?.id;
    await _sessionStorage.saveAvatarUrl(avatarUrl, userId: userId);
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(avatarUrl: avatarUrl);
      final session = await _sessionStorage.getSession();
      if (session != null) {
        await _sessionStorage.saveSession(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
          accessExpiresAt: session.accessExpiresAt,
          user: _currentUser!,
        );
      }

      if (_accessToken != null && _accessToken!.isNotEmpty) {
        try {
          final updated = await _authService.updateProfile(
            accessToken: _accessToken!,
            avatarUrl: avatarUrl,
          );
          _currentUser = updated;
        } catch (e) {
          debugPrint('[AuthController] Avatar database sync notice: $e');
        }
      }
    }
    notifyListeners();
  }

  /// Sets or updates the active authenticated user in the controller.
  void setCurrentUser(AuthUser? user) {
    _currentUser = user;
    _status = user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  AuthSessionStorage get sessionStorage => _sessionStorage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
