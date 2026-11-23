import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/firebase_push_config.dart';
import '../../appointments/data/appointments_state_controller.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../../blood_requests/data/blood_state_controller.dart';
import 'models/app_notification_model.dart';

/// Controller managing real-time & push notifications for blood donation coordination:
/// - Subscribes to `public.user_notifications` via Supabase Realtime for instant foreground banners
/// - Registers & cleans up device push tokens in `public.user_push_tokens` on login/logout
/// - Automatically refreshes [BloodStateController] when a blood coordination push arrives
class PushNotificationController extends ChangeNotifier {
  static final PushNotificationController _instance =
      PushNotificationController._internal();
  factory PushNotificationController() => _instance;

  PushNotificationController._internal() {
    _lastAuthenticatedUserId = AuthController.instance.currentUser?.id;
    AuthController.instance.addListener(_onAuthChanged);
    if (!_isTestEnv) {
      unawaited(initializeForCurrentUser());
    }
  }

  final List<AppNotificationModel> _notifications = [];
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  RealtimeChannel? _realtimeChannel;
  String? _lastAuthenticatedUserId;
  String? _currentDeviceToken;
  AppNotificationModel? _pendingSystemTrayTap;
  void Function(AppNotificationModel notification)? _onForegroundPushReceived;
  void Function(AppNotificationModel notification)? _onSystemTrayPushTapped;

  // Persisted alert preferences (synced with doctor_profiles + local secure storage)
  bool _newBookingAlertsEnabled = true;
  bool _soundAndVibrationEnabled = true;
  int _feedbackTriggerCount = 0;

  List<AppNotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get hasUnread => unreadCount > 0;
  bool get newBookingAlertsEnabled => _newBookingAlertsEnabled;
  bool get soundAndVibrationEnabled => _soundAndVibrationEnabled;
  int get feedbackTriggerCount => _feedbackTriggerCount;

  bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  String get _activeUserId {
    final customUserId = AuthController.instance.currentUser?.id;
    if (customUserId != null && customUserId.isNotEmpty) {
      return customUserId;
    }
    try {
      final supaUserId = Supabase.instance.client.auth.currentUser?.id;
      if (supaUserId != null && supaUserId.isNotEmpty) {
        return supaUserId;
      }
    } catch (_) {}
    return 'default_user';
  }

  SupabaseClient? get _supabaseOrNull {
    if (_isTestEnv) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Registers a listener to display a foreground heads-up push banner when a notification arrives.
  void setForegroundPushHandler(
    void Function(AppNotificationModel notification)? handler,
  ) {
    _onForegroundPushReceived = handler;
  }

  /// Registers a listener to deep-route when the user taps an OS system tray notification.
  void setSystemTrayTapHandler(
    void Function(AppNotificationModel notification)? handler,
  ) {
    _onSystemTrayPushTapped = handler;
    if (handler != null && _pendingSystemTrayTap != null) {
      final pending = _pendingSystemTrayTap!;
      _pendingSystemTrayTap = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onSystemTrayPushTapped?.call(pending);
      });
    }
  }

  /// Called when the user taps an OS notification from the background or terminated state.
  void handleSystemTrayNotificationTap(AppNotificationModel notification) {
    if (!_notifications.any((n) => n.id == notification.id)) {
      _notifications.insert(0, notification);
      notifyListeners();
    }
    if (_onSystemTrayPushTapped != null) {
      _onSystemTrayPushTapped!.call(notification);
    } else {
      _pendingSystemTrayTap = notification;
    }
  }

  void _onAuthChanged() {
    final newUserId = AuthController.instance.currentUser?.id;
    final previousUserId = _lastAuthenticatedUserId;
    _lastAuthenticatedUserId = newUserId;

    // Issue #1 Guard: When user logs out, immediately remove their device push token
    // so the next account on this phone never receives the previous user's alerts.
    if (previousUserId != null &&
        previousUserId.isNotEmpty &&
        (newUserId == null || newUserId.isEmpty)) {
      unawaited(removeDevicePushTokens(previousUserId));
      _unsubscribeRealtime();
      _notifications.clear();
      _newBookingAlertsEnabled = true;
      _soundAndVibrationEnabled = true;
      notifyListeners();
      return;
    }

    if (newUserId != null && newUserId.isNotEmpty) {
      unawaited(initializeForCurrentUser());
    }
  }

  /// Updates alert preferences locally (and persists to device storage).
  Future<void> updatePreferences({
    bool? newBookingAlertsEnabled,
    bool? soundAndVibrationEnabled,
  }) async {
    var changed = false;
    if (newBookingAlertsEnabled != null &&
        _newBookingAlertsEnabled != newBookingAlertsEnabled) {
      _newBookingAlertsEnabled = newBookingAlertsEnabled;
      changed = true;
    }
    if (soundAndVibrationEnabled != null &&
        _soundAndVibrationEnabled != soundAndVibrationEnabled) {
      _soundAndVibrationEnabled = soundAndVibrationEnabled;
      changed = true;
    }

    if (changed) {
      notifyListeners();
    }

    if (!_isTestEnv) {
      final userId = _activeUserId;
      try {
        if (newBookingAlertsEnabled != null) {
          await _storage.write(
            key: 'notif_pref_new_bookings_$userId',
            value: newBookingAlertsEnabled ? 'true' : 'false',
          );
        }
        if (soundAndVibrationEnabled != null) {
          await _storage.write(
            key: 'notif_pref_sound_vibration_$userId',
            value: soundAndVibrationEnabled ? 'true' : 'false',
          );
        }
      } catch (e) {
        debugPrint(
          'PushNotificationController: failed to persist preferences ($e)',
        );
      }
    }
  }

  /// Restores notification preferences from device storage & doctor_profiles.
  Future<void> loadPreferencesForCurrentUser() async {
    final userId = _activeUserId;
    if (_isTestEnv || userId == 'default_user') return;

    try {
      final storedBookings = await _storage.read(
        key: 'notif_pref_new_bookings_$userId',
      );
      final storedSound = await _storage.read(
        key: 'notif_pref_sound_vibration_$userId',
      );
      if (storedBookings != null) {
        _newBookingAlertsEnabled = storedBookings != 'false';
      }
      if (storedSound != null) {
        _soundAndVibrationEnabled = storedSound != 'false';
      }

      final client = _supabaseOrNull;
      if (client != null && AuthController.instance.currentUser?.isDoctor == true) {
        final row = await client
            .from('doctor_profiles')
            .select('notify_new_bookings, notify_sound_vibration')
            .eq('user_id', userId)
            .maybeSingle();
        if (row != null) {
          if (row['notify_new_bookings'] is bool) {
            _newBookingAlertsEnabled = row['notify_new_bookings'] as bool;
          }
          if (row['notify_sound_vibration'] is bool) {
            _soundAndVibrationEnabled = row['notify_sound_vibration'] as bool;
          }
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint(
        'PushNotificationController: failed to load preferences ($e)',
      );
    }
  }

  /// Plays a brief tactile & sound feedback preview when Sound & Vibration is enabled.
  void playAlertFeedbackPreview() {
    if (!_soundAndVibrationEnabled) return;
    _feedbackTriggerCount++;
    if (!_isTestEnv) {
      HapticFeedback.lightImpact();
      unawaited(SystemSound.play(SystemSoundType.click));
    }
  }

  /// Loads notifications, registers device token, and attaches the Supabase Realtime listener.
  Future<void> initializeForCurrentUser() async {
    final userId = _activeUserId;
    if (userId == 'default_user') return;

    await loadPreferencesForCurrentUser();
    await loadNotificationsFromDb();
    final fcmToken =
        _currentDeviceToken ?? await FirebasePushConfig.getFcmTokenOrNull();
    await registerDevicePushToken(
      fcmToken ??
          'realtime_${userId.substring(0, userId.length > 8 ? 8 : userId.length)}',
    );
    _subscribeRealtime(userId);
  }

  /// Fetches the user's recent notifications from `public.user_notifications`.
  Future<void> loadNotificationsFromDb() async {
    final client = _supabaseOrNull;
    final userId = _activeUserId;
    if (client == null || userId == 'default_user') return;

    try {
      final rows = await client
          .from('user_notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(30);

      _notifications
        ..clear()
        ..addAll(rows.map(AppNotificationModel.fromMap));
      notifyListeners();
    } catch (e) {
      debugPrint('PushNotificationController: failed to load notifications ($e)');
    }
  }

  /// Registers a device push token (`fcm_token`) in `public.user_push_tokens`.
  Future<void> registerDevicePushToken(
    String token, {
    String? platform,
  }) async {
    _currentDeviceToken = token;
    final client = _supabaseOrNull;
    final userId = _activeUserId;
    if (client == null || userId == 'default_user' || token.isEmpty) return;

    final resolvedPlatform = platform ??
        (kIsWeb
            ? 'web'
            : (Platform.isIOS ? 'ios' : 'android'));

    try {
      await client.from('user_push_tokens').upsert(
        {
          'user_id': userId,
          'fcm_token': token,
          'device_platform': resolvedPlatform,
          'updated_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'user_id,fcm_token',
      );
    } catch (e) {
      debugPrint('PushNotificationController: failed to register token ($e)');
    }
  }

  /// Removes device push tokens for [userId] upon logout so stale notifications are prevented.
  Future<void> removeDevicePushTokens(String userId) async {
    final client = _supabaseOrNull;
    if (client == null || userId.isEmpty || userId == 'default_user') return;

    try {
      if (_currentDeviceToken != null && _currentDeviceToken!.isNotEmpty) {
        await client
            .from('user_push_tokens')
            .delete()
            .eq('user_id', userId)
            .eq('fcm_token', _currentDeviceToken!);
      } else {
        await client.from('user_push_tokens').delete().eq('user_id', userId);
      }
    } catch (e) {
      debugPrint('PushNotificationController: failed to remove token ($e)');
    }
  }

  void _subscribeRealtime(String userId) {
    final client = _supabaseOrNull;
    if (client == null) return;

    _unsubscribeRealtime();

    try {
      _realtimeChannel = client
          .channel('public:user_notifications:$userId')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'user_notifications',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_id',
              value: userId,
            ),
            callback: (payload) {
              final newRow = payload.newRecord;
              if (newRow.isEmpty) return;
              final notification = AppNotificationModel.fromMap(newRow);
              _handleIncomingPushNotification(notification);
            },
          )
          .subscribe();
    } catch (e) {
      debugPrint('PushNotificationController: realtime subscribe error ($e)');
    }
  }

  void _unsubscribeRealtime() {
    if (_realtimeChannel != null) {
      try {
        _supabaseOrNull?.removeChannel(_realtimeChannel!);
      } catch (_) {}
      _realtimeChannel = null;
    }
  }

  void _handleIncomingPushNotification(AppNotificationModel notification) {
    final isBookingAlert = notification.type == 'new_appointment_booking';

    if (isBookingAlert) {
      // Keep the doctor's appointment queue synced in real time regardless of alert mute
      if (!_isTestEnv) {
        unawaited(AppointmentsStateController().loadFromDatabase());
      }
      // Honor "New Patient Booking Alerts" toggle
      if (!_newBookingAlertsEnabled) {
        return;
      }
    }

    if (_notifications.any((n) => n.id == notification.id)) return;

    _notifications.insert(0, notification);
    notifyListeners();

    // Honor "Sound & Vibration" toggle
    if (_soundAndVibrationEnabled) {
      _feedbackTriggerCount++;
      if (!_isTestEnv) {
        HapticFeedback.mediumImpact();
        unawaited(SystemSound.play(SystemSoundType.alert));
      }
    }

    if (!_isTestEnv && !isBookingAlert) {
      // Issue #2 Guard: Automatically sync BloodStateController when a push arrives in foreground
      unawaited(BloodStateController().loadFromDatabase());
    }

    _onForegroundPushReceived?.call(notification);
  }

  /// Delivers an immediate in-app push notification (used for local feedback & testing).
  void deliverLocalPushNotification(AppNotificationModel notification) {
    _handleIncomingPushNotification(notification);
  }

  /// Marks a single notification as read.
  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index == -1) return;

    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();

    final client = _supabaseOrNull;
    if (client != null) {
      try {
        await client
            .from('user_notifications')
            .update({'is_read': true}).eq('id', notificationId);
      } catch (_) {}
    }
  }

  /// Marks all notifications for the current user as read.
  Future<void> markAllAsRead() async {
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    notifyListeners();

    final client = _supabaseOrNull;
    final userId = _activeUserId;
    if (client != null && userId != 'default_user') {
      try {
        await client
            .from('user_notifications')
            .update({'is_read': true}).eq('user_id', userId);
      } catch (_) {}
    }
  }

  /// Resets in-memory state for widget tests.
  void resetForTesting() {
    _notifications.clear();
    _onForegroundPushReceived = null;
    notifyListeners();
  }
}

