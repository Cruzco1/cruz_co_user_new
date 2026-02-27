// notification_controller.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:truck_dropp/app_modules/notification/model/notification_model.dart';
import 'package:truck_dropp/app_modules/notification/notification_screen.dart';

import '../../../data/data_sources/remote/api_manager.dart';
import '../../../utils/constants/api_constant.dart';

// notification_controller.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class NotificationController extends GetxController {
  RxList<NotificationData> notificationsList = <NotificationData>[].obs;
  RxBool isLoading = false.obs;
  int page = 1;

  @override
  void onInit() {
    super.onInit();
    firstLoadNotificationList();
  }

firstLoadNotificationList({bool loading = true}) async {
    debugPrint(
        '=========================start get notificationList=========================');
    try {
      if (loading) isLoading(true);

      var response = await ApiManager().requestAPi(
        '${ApiConstant.notificationList}?page=$page',
        method: APIMethod.get,
      );

      var jsonData = jsonDecode(response.toString());

      if (response != null && jsonData['status_code'] == 200) {
        debugPrint("Full API Response: $jsonData");

        // Parse the response using your updated model
        var parsedResponse = notificationResponseFromJson(response);

        debugPrint(
            "Parsed notifications count: ${parsedResponse.data.data.length}");
        debugPrint("Total notifications: ${parsedResponse.data.total}");
        debugPrint("Current page: ${parsedResponse.data.currentPage}");
        debugPrint("Last page: ${parsedResponse.data.lastPage}");

        if (parsedResponse.data.data.isNotEmpty) {
          debugPrint(
              "First notification: ${parsedResponse.data.data[0].title}");
        }

        // Update your notifications list with the actual data array
        notificationsList.value = parsedResponse.data.data;

        if (Get.isRegistered<NotificationController>()) {
          update();
        }

        debugPrint('Notifications loaded successfully');
      } else {
        debugPrint('API returned non-200 status: ${jsonData['status_code']}');
      }

      isLoading(false);
    } catch (e, stacktrace) {
      debugPrint('Error in firstLoadNotificationList: $e');
      debugPrint('Stacktrace: $stacktrace');
      isLoading(false);
    }
  }
  // Mark notification as read
  markAsRead(int notificationId) async {
    try {
      var response = await ApiManager().requestAPi(
        '${ApiConstant.seenNotification}/$notificationId',
        method: APIMethod.post,
      );

      var jsonData = jsonDecode(response.toString());

      if (response != null && jsonData['status_code'] == 200) {
        // Update local notification status
        int index = notificationsList.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          notificationsList[index].isSeen = true;
          notificationsList.refresh();
        }
      }
    } catch (e, stacktrace) {
      debugPrint('Error marking notification as read: $stacktrace');
    }
  }

  // Clear all notifications
  clearAllNotifications() async {
    try {
      var response = await ApiManager().requestAPi(
        ApiConstant.seeanAll,
        method: APIMethod.delete,
      );

      var jsonData = jsonDecode(response.toString());

      if (response != null && jsonData['status_code'] == 200) {
        notificationsList.clear();
        update();
      }
    } catch (e, stacktrace) {
      debugPrint('Error clearing notifications: $stacktrace');
    }
  }

  // Get unread notifications count
  int get unreadCount => notificationsList.where((n) => !n.isSeen).length;

  @override
  void onClose() {
    super.onClose();
  }
}
