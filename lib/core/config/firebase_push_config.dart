import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;

import '../../features/notifications/data/models/app_notification_model.dart';
import '../../features/notifications/data/push_notification_controller.dart';

/// Top-level background message handler required by Firebase Cloud Messaging
/// when the app is in the background or terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

/// Centralized Firebase Cloud Messaging (FCM) initialization, permission request,
/// device token synchronization, and background/terminated tap routing.
abstract final class FirebasePushConfig {
  static bool _initialized = false;

  static bool get _isSupportedMobilePlatform =>
      !kIsWeb &&
      !Platform.environment.containsKey('FLUTTER_TEST') &&
      (Platform.isAndroid || Platform.isIOS);

  /// Initializes Firebase Core and Firebase Cloud Messaging on Android & iOS.
  static Future<void> initialize() async {
    if (_initialized || !_isSupportedMobilePlatform) return;

    try {
      await Firebase.initializeApp();
      _initialized = true;

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;

      // Request notification permissions (Android 13+ POST_NOTIFICATIONS & iOS)
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Fetch and register initial FCM device token
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await PushNotificationController().registerDevicePushToken(token);
      }

      // Listen for FCM token refreshes
      messaging.onTokenRefresh.listen((newToken) {
        if (newToken.isNotEmpty) {
          unawaited(
            PushNotificationController().registerDevicePushToken(newToken),
          );
        }
      });

      // Handle foreground FCM push messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final model = _remoteMessageToModel(message);
        if (model != null) {
          PushNotificationController().deliverLocalPushNotification(model);
        }
      });

      // Handle notification tap when app was in background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final model = _remoteMessageToModel(message);
        if (model != null) {
          PushNotificationController().handleSystemTrayNotificationTap(model);
        }
      });

      // Handle notification tap that launched the app from terminated state
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        final model = _remoteMessageToModel(initialMessage);
        if (model != null) {
          PushNotificationController().handleSystemTrayNotificationTap(model);
        }
      }
    } catch (e) {
      debugPrint('FirebasePushConfig: initialization skipped or failed ($e)');
    }
  }

  /// Fetches the live FCM device token if Firebase is initialized on this device.
  static Future<String?> getFcmTokenOrNull() async {
    if (!_initialized || !_isSupportedMobilePlatform) return null;
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }

  static AppNotificationModel? _remoteMessageToModel(RemoteMessage message) {
    final notification = message.notification;
    final data = message.data;
    final title = notification?.title ?? data['title']?.toString() ?? '';
    final body = notification?.body ?? data['body']?.toString() ?? '';
    if (title.isEmpty && body.isEmpty) return null;

    return AppNotificationModel(
      id: data['notification_id']?.toString() ??
          message.messageId ??
          'FCM-${DateTime.now().millisecondsSinceEpoch}',
      userId: data['user_id']?.toString() ?? '',
      type: data['type']?.toString() ?? 'general',
      title: title,
      body: body,
      requestId: data['request_id']?.toString().isNotEmpty == true
          ? data['request_id'].toString()
          : null,
      offerId: data['offer_id']?.toString().isNotEmpty == true
          ? data['offer_id'].toString()
          : null,
      isRead: false,
      createdAt: message.sentTime ?? DateTime.now(),
    );
  }
}

