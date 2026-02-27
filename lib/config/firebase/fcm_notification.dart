

import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  // Background handler - TOP LEVEL function hona chahiye
  @pragma('vm:entry-point')
  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    print("Background Notification Received: ${message.messageId}");
    await NotificationService.showNotification(message); // Same logic for foreground/background
  }

  static Future<void> initialize() async {
    // Firebase init already done in main.dart

    // Request permission (Critical for iOS)
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      carPlay: false,
      criticalAlert: false,
      announcement: false,
    );

    // iOS Foreground Settings (Critical)
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Local Notification Initialization
    const AndroidInitializationSettings android = AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(android: android, iOS: ios);

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
        print("Notification Tapped: ${details.payload}");
        // Handle tap here
      },
    );

    // Background handler register
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Foreground handler
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Foreground Notification: ${message.data}");
      showNotification(message);
    });

    // App opened from terminated state
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        print("Launched from notification (terminated): ${message.data}");
        // Handle navigation
      }
    });

    // App opened from background
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("Notification opened app: ${message.data}");
      // Handle navigation
    });

    // Print token
    String? token = await FirebaseMessaging.instance.getToken();
    print("FCM Token: $token");
  }

  static Future<void> showNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    Map<String, dynamic> data = message.data;

    if (notification == null) return;

    String title = notification.title ?? data['title'] ?? "Notification";
    String body = notification.body ?? data['message'] ?? "";

    // Image handling
    if (data['image'] != null && data['image'].toString().isNotEmpty) {
      await _showBigPictureNotification(title, body, data['image']);
    } else {
      await _showSimpleNotification(title, body);
    }
  }

  static Future<void> _showSimpleNotification(String title, String body) async {
    const AndroidNotificationDetails android = AndroidNotificationDetails(
      'default_channel',
      'General Notifications',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const DarwinNotificationDetails ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(android: android, iOS: ios);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  static Future<void> _showBigPictureNotification(String title, String body, String imageUrl) async {
    try {
      final bytes = await _downloadImage(imageUrl);
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/notification_image.jpg';
      await File(filePath).writeAsBytes(bytes);

      final BigPictureStyleInformation bigPictureStyle = BigPictureStyleInformation(
        FilePathAndroidBitmap(filePath),
        largeIcon: FilePathAndroidBitmap(filePath),
      );

      final AndroidNotificationDetails android = AndroidNotificationDetails(
        'big_picture_channel',
        'Big Picture Notifications',
        styleInformation: bigPictureStyle,
        importance: Importance.high,
        priority: Priority.high,
      );

      final DarwinNotificationDetails ios = DarwinNotificationDetails(
        attachments: [DarwinNotificationAttachment(filePath)],
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final NotificationDetails details = NotificationDetails(android: android, iOS: ios);

      await _notifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        details,
      );
    } catch (e) {
      print("Image notification failed: $e");
      _showSimpleNotification(title, body);
    }
  }

  static Future<Uint8List> _downloadImage(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    }
    throw Exception("Failed to download image");
  }
}

