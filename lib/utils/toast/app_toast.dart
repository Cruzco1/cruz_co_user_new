import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../app_imports/app_imports.dart';

SnackbarController appSnackBar({
  required String tileText,
  required String descriptionText,
  SnackPosition snackPosition = SnackPosition.BOTTOM,
  int duration = 2,
  Color textColor = Colors.white,
  Color backgroundColor = const Color(0xff2B3EA8),
}) {
  return Get.snackbar(
    tileText,
    descriptionText,
    snackPosition: snackPosition,
    duration: Duration(seconds: duration),
    colorText: textColor,
    backgroundColor: backgroundColor,
  );
}

appToastView({required String title, bool onTop = false}) {
  return  Fluttertoast.showToast(
      msg: title,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 5,
      backgroundColor: AppColors.PRIMARY_COLOR,
      textColor: AppColors.WHITE_COLOR,
      fontSize: 16.0);
}

// void showTopSnackBar(String message) {
//   Get.snackbar('', '',
//       messageText: AppText(text: message, color: AppColors.WHITE_COLOR),
//       backgroundColor: AppColors.PRIMARY_COLOR);
// }
