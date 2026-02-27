// ignore_for_file: prefer_const_constructors, must_be_immutable
import 'package:get/get.dart';

import '../app_imports/app_imports.dart';

class AppPaddings {
  static EdgeInsets defaultPadding =
      Get.height > 535 ? EdgeInsets.all(16) : EdgeInsets.all(08);
  static const EdgeInsets topOnly = EdgeInsets.only(top: 16);
  static const EdgeInsets bottomOnly = EdgeInsets.only(bottom: 16);
  static const EdgeInsets leftOnly = EdgeInsets.only(left: 16);
  static const EdgeInsets rightOnly = EdgeInsets.only(right: 16);
  static const EdgeInsets vertical = EdgeInsets.symmetric(vertical: 16);
  static const EdgeInsets horizontal = EdgeInsets.symmetric(horizontal: 16);
  static const EdgeInsets horizontal10 = EdgeInsets.symmetric(horizontal: 10);
  static const EdgeInsets horizontal5 = EdgeInsets.symmetric(horizontal: 5);
}
