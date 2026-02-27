// notification_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:timeago/timeago.dart' as timeago;
import 'package:truck_dropp/app_modules/notification/controller/notification_controller.dart';
import 'package:truck_dropp/app_modules/notification/model/notification_model.dart'
    show NotificationData;
import 'package:truck_dropp/utils/app_imports/app_imports.dart';
import 'package:truck_dropp/utils/loader/app_loader.dart';

import '../../utils/home_app_bar.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NotificationController>(
      init: NotificationController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: Colors.white,
          // appBar: AppBar(
          //   title: Text(
          //     'Notifications',
          //     style: TextStyle(
          //       color: Colors.white,
          //       fontSize: 18,
          //       fontWeight: FontWeight.w600,
          //     ),
          //   ),
          //   centerTitle: true,
          //   backgroundColor: AppColors.PRIMARY_COLOR,
          //   elevation: 1,
          //   // leading: IconButton(
          //   //   icon: Icon(Icons.arrow_back, color: Colors.black),
          //   //   onPressed: () => Get.back(),
          //   // ),
          //   actions: [
          //     if (controller.notificationsList.isNotEmpty)
          //       PopupMenuButton<String>(
          //         icon: Icon(Icons.more_vert, color: Colors.black),
          //         onSelected: (value) {
          //           if (value == 'clear_all') {
          //             _showClearAllDialog(controller);
          //           }
          //         },
          //         itemBuilder: (context) => [
          //           PopupMenuItem(
          //             value: 'clear_all',
          //             child: Text('Clear All'),
          //           ),
          //         ],
          //       ),
          //   ],
          // ),
          body: Column(
            children: [
              PrimaryAppBarHome(
                isPrefix: false,
                appBarColor: AppColors.WHITE_COLOR,
              ),
              Obx(() {
                if (controller.isLoading.value &&
                    controller.notificationsList.isEmpty) {
                  return Center(child: customLoader(AppColors.PRIMARY_COLOR));
                }

                if (controller.notificationsList.isEmpty) {
                  return _buildEmptyState();
                }

                return Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await controller.firstLoadNotificationList(
                          loading: false);
                    },
                    color: Colors.orange,
                    child: ListView.separated(
                      padding: EdgeInsets.all(16),
                      itemCount: controller.notificationsList.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final notification =
                            controller.notificationsList[index];
                        return _buildNotificationCard(notification, controller);
                      },
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            'No Notifications',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'You\'ll see notifications here when you get them',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(
      NotificationData notification, NotificationController controller) {
    return GestureDetector(
      onTap: () {
        if (!notification.isSeen) {
          controller.markAsRead(notification.id);
        }
        // Handle notification tap action here
        _handleNotificationTap(notification);
      },
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notification.isSeen ? Colors.white : Colors.orange.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: notification.isSeen
                ? Colors.grey.shade200
                : Colors.orange.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notification icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.PRIMARY_COLOR,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                _getNotificationIcon(notification.type),
                color: Colors.white,
                size: 20,
              ),
            ),
            SizedBox(width: 12),
            // Notification content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        notification.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: notification.isSeen
                              ? FontWeight.w500
                              : FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      if (!notification.isSeen)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(
                    notification.body,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    _formatTime(notification.createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'order':
      case 'user':
        return Icons.shopping_bag;
      case 'delivery':
        return Icons.delivery_dining;
      case 'payment':
        return Icons.payment;
      case 'promotion':
        return Icons.local_offer;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationIconColor(String type) {
    switch (type.toLowerCase()) {
      case 'order':
      case 'user':
        return AppColors.PRIMARY_COLOR;
      case 'delivery':
        return Colors.green;
      case 'payment':
        return Colors.blue;
      case 'promotion':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _formatTime(String timestamp) {
    try {
      DateTime dateTime = DateTime.parse(timestamp);
      return '';
      // return timeago.format(dateTime, locale: 'en_short');
    } catch (e) {
      return '';
    }
  }

  void _handleNotificationTap(NotificationData notification) {
    // Handle different notification types
    switch (notification.type.toLowerCase()) {
      case 'order':
      case 'user':
        // Navigate to order details or order list
        // Get.toNamed('/order-details', arguments: notification.id);
        break;
      case 'delivery':
        // Navigate to delivery tracking
        // Get.toNamed('/delivery-tracking');
        break;
      case 'payment':
        // Navigate to payment history
        // Get.toNamed('/payment-history');
        break;
      default:
        // Default action
        break;
    }
  }

  void _showClearAllDialog(NotificationController controller) {
    Get.dialog(
      AlertDialog(
        title: Text('Clear All Notifications'),
        content: Text(
            'Are you sure you want to clear all notifications? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.clearAllNotifications();
            },
            child: Text(
              'Clear All',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
