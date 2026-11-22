import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/firebase_push_config.dart';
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
  RealtimeChannel? _realtimeChannel;
  String? _lastAuthenticatedUserId;
  String? _currentDeviceToken;
  AppNotificationModel? _pendingSystemTrayTap;
  void Function(AppNotificationModel notification)? _onForegroundPushReceived;
  void Function(AppNotificationModel notification)? _onSystemTrayPushTapped;

  List<AppNotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get hasUnread => unreadCount > 0;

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
      notifyListeners();
      return;
    }

    if (newUserId != null && newUserId.isNotEmpty) {
      unawaited(initializeForCurrentUser());
    }
  }

  /// Loads notifications, registers device token, and attaches the Supabase Realtime listener.
  Future<void> initializeForCurrentUser() async {
    final userId = _activeUserId;
    if (userId == 'default_user') return;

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
    if (_notifications.any((n) => n.id == notification.id)) return;

    _notifications.insert(0, notification);
    notifyListeners();

    if (!_isTestEnv) {
      HapticFeedback.mediumImpact();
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

