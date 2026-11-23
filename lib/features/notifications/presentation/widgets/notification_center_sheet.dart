import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../blood_requests/data/blood_state_controller.dart';
import '../../../blood_requests/presentation/screens/donation_tracking_screen.dart';
import '../../../blood_requests/presentation/screens/request_details_screen.dart';
import '../../../dashboard/presentation/screens/doctor_dashboard_screen.dart';
import '../../../donors/presentation/widgets/donor_profile_sheet.dart';
import '../../data/models/app_notification_model.dart';
import '../../data/push_notification_controller.dart';

/// Bottom sheet & foreground heads-up push banner for Blood Donation notifications.
class NotificationCenterSheet extends StatelessWidget {
  const NotificationCenterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NotificationCenterSheet(),
    );
  }

  /// Displays a floating heads-up push banner when a real-time notification arrives in foreground.
  static void showForegroundBanner(
    BuildContext context,
    AppNotificationModel notification,
  ) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.navy,
          elevation: 8,
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          duration: const Duration(seconds: 5),
          content: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: notification.type == 'new_appointment_booking'
                      ? AppColors.primary.withValues(alpha: 0.28)
                      : AppColors.bloodRed.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  notification.type == 'new_appointment_booking'
                      ? Icons.calendar_month_rounded
                      : Icons.notifications_active_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notification.body,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'দেখুন',
            textColor: const Color(0xFF38BDF8),
            onPressed: () {
              navigateForNotification(context, notification);
            },
          ),
        ),
      );
  }

  /// Deep-routes the user to the appropriate Blood screen when a notification is tapped.
  static void navigateForNotification(
    BuildContext context,
    AppNotificationModel notification,
  ) {
    PushNotificationController().markAsRead(notification.id);

    if (notification.type == 'new_appointment_booking') {
      AppointmentsStateController().loadFromDatabase();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const DoctorDashboardScreen(initialTab: 1),
        ),
      );
      return;
    }

    final bloodCtrl = BloodStateController();
    final reqId = notification.requestId;

    if (notification.type == 'receipt_confirmed') {
      DonorProfileSheet.show(context);
      return;
    }

    if (reqId != null && reqId.isNotEmpty) {
      final req = bloodCtrl.getRequestById(reqId);
      final offer = bloodCtrl.getOfferForRequest(reqId);

      if ((notification.type == 'offer_accepted' ||
              notification.type == 'offer_progress_updated') &&
          req != null &&
          offer != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DonationTrackingScreen(
              request: req,
              offer: offer,
            ),
          ),
        );
        return;
      }

      if (req != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RequestDetailsScreen(requestId: reqId),
          ),
        );
        return;
      }
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'new_appointment_booking':
        return Icons.calendar_month_rounded;
      case 'offer_submitted':
        return Icons.volunteer_activism_rounded;
      case 'offer_accepted':
        return Icons.handshake_rounded;
      case 'offer_progress_updated':
        return Icons.local_shipping_rounded;
      case 'receipt_confirmed':
        return Icons.workspace_premium_rounded;
      case 'urgent_request_created':
        return Icons.emergency_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'new_appointment_booking':
        return AppColors.primary;
      case 'offer_submitted':
        return AppColors.primary;
      case 'offer_accepted':
        return const Color(0xFF0D9488);
      case 'offer_progress_updated':
        return const Color(0xFFD97706);
      case 'receipt_confirmed':
        return const Color(0xFF16A34A);
      case 'urgent_request_created':
        return AppColors.bloodRed;
      default:
        return AppColors.primary;
    }
  }

  String _formatRelativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final pushCtrl = PushNotificationController();

    return ListenableBuilder(
      listenable: pushCtrl,
      builder: (context, _) {
        final items = pushCtrl.notifications;
        final unread = pushCtrl.unreadCount;

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 56),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.78,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.96),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    border: Border.all(
                      color: Colors.white,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      AuthController.instance.currentUser?.isDoctor ==
                                              true
                                          ? 'Practice Notifications'
                                          : 'Blood Notifications',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.titleMedium.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                  ),
                                  if (unread > 0) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.bloodRed,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '$unread new',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (unread > 0)
                              TextButton(
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                onPressed: pushCtrl.markAllAsRead,
                                child: const Text(
                                  'Mark all read',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 48,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.notifications_none_rounded,
                                  color: AppColors.primary,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                'No notifications yet',
                                style: AppTypography.titleMedium.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Real-time alerts for blood offers, handshake confirmations, live donor arrival, and urgent requests appear here.',
                                textAlign: TextAlign.center,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Flexible(
                          child: RefreshIndicator(
                            color: AppColors.bloodRed,
                            onRefresh: () => pushCtrl.loadNotificationsFromDb(),
                            child: ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              final accent = _colorForType(item.type);
                              return Material(
                                color: item.isRead
                                    ? AppColors.background
                                    : accent.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    navigateForNotification(context, item);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: item.isRead
                                            ? AppColors.border
                                            : accent.withValues(alpha: 0.28),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color:
                                                accent.withValues(alpha: 0.14),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            _iconForType(item.type),
                                            color: accent,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      item.title,
                                                      style: TextStyle(
                                                        fontSize: 13.5,
                                                        fontWeight: item.isRead
                                                            ? FontWeight.w700
                                                            : FontWeight.w800,
                                                        color: AppColors.navy,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    _formatRelativeTime(
                                                      item.createdAt,
                                                    ),
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                item.body,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color:
                                                      AppColors.textSecondary,
                                                  height: 1.4,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!item.isRead) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            margin:
                                                const EdgeInsets.only(top: 6),
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: accent,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

