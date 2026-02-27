import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:truck_dropp/app_modules/PaymentMethod/Controller/payment_controller.dart';
import 'package:truck_dropp/firebase_options.dart';

import 'App/my_app.dart';
// import 'app_modules/PaymentMethod/Controller/payment_controller.dart';
import 'config/firebase/fcm_notification.dart';
import 'data/services/permission/service_locator.dart';

final storageBox = GetStorage();
var paymentController = Get.put(PaymentController());
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
   await paymentController.initStripe();
  setupServiceLocator();
  //- For Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
 // await NotificationService.initialize(); // Bas yahi call karo
//   await NotificationService.initializeNotification();
// //  await Firebase.initializeApp();
//   await initMessaging();
  await GetStorage.init();
  // checkInternetConnection();
  runApp(MyApp());
}
