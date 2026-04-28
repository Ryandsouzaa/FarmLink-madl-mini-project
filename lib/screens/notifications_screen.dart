import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/notification_controller.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const String routeName = '/notifications';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NotificationController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundGradientStart,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.textDark),
        actions: [
          if (controller.notifications.isNotEmpty)
            TextButton(
              onPressed: () => controller.markAllAsRead(),
              child: const Text('Mark all as read'),
            ),
        ],
      ),
      body: _buildBody(controller),
    );
  }

  Widget _buildBody(NotificationController controller) {
    if (controller.isLoading && controller.notifications.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null && controller.notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(controller.errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => controller.loadNotifications(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (controller.notifications.isEmpty) {
      return const Center(
        child: Text(
          'You have no notifications.',
          style: TextStyle(color: AppColors.textGrey, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: controller.notifications.length,
      itemBuilder: (context, index) {
        final notification = controller.notifications[index];
        final bool isUnread = !notification.isRead;

        return InkWell(
          onTap: isUnread ? () => controller.markAsRead(notification.id) : null,
          child: Container(
            color: isUnread ? const Color(0xFFF0FDF4) : Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isUnread ? const Color(0xFFDCFCE7) : const Color(0xFFF3F4F6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getIconForType(notification.type),
                    color: isUnread ? AppColors.primary : AppColors.textGrey,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: isUnread ? FontWeight.w700 : FontWeight.w600,
                                color: isUnread ? AppColors.textDark : AppColors.textGrey,
                              ),
                            ),
                          ),
                          Text(
                            notification.timeLabel,
                            style: TextStyle(
                              fontSize: 12,
                              color: isUnread ? AppColors.primary : AppColors.textGrey,
                              fontWeight: isUnread ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.message,
                        style: TextStyle(
                          fontSize: 14,
                          color: isUnread ? AppColors.textDark : AppColors.textGrey,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isUnread) ...[
                  const SizedBox(width: 12),
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'order_placed':
        return Icons.shopping_cart;
      case 'order_accepted':
        return Icons.check_circle;
      case 'order_rejected':
        return Icons.cancel;
      case 'order_shipped':
        return Icons.local_shipping;
      default:
        return Icons.notifications;
    }
  }
}
