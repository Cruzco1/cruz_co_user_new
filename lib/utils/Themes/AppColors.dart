// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class AppColors {
  static Color PRIMARY_COLOR = const Color(0xFF40B6EE);
  // static Color PRIMARY_COLOR = const Color(0xff51AB30);
  static Color PRIMARY_COLOR_LIGHT = const Color(0xffB8870D);
  static Color PRIMARY_COLOR_Dark = const Color(0xffB8870D);
  // const Color(0xff00342c);

  static Color LIGHT_GREY_COLOR = const Color(0xFFEFEFF7);
  static Color BLACK = const Color(0xff000000);
  static Color GRAY = const Color(0xff959595);
  static Color TRANSPARENT_COLOR = Colors.transparent;
  static Color YELLOW_COLOR = Color(0xFFFCD23D);
  static Color ORGANE_COLOR = Color(0xFFFF934D);
  static Color GREEN_COLOR = Color(0xFF009A59);
  static Color RED_COLOR = const Color(0xFFDC2E45);
  static Color WHITE_COLOR = const Color(0xffFFFFFF);
  static Color Gray_light = const Color(0xffECF0F4);
  static Color SCAFFOLD_BLUE_BACKGROUND = const Color(0xFF3B3B9E);
  static Color TH_GREY_COLOR = const Color.fromARGB(255, 138, 142, 150);
}

class GetTheme extends GetxController {
  var isDark = true.obs;

  updateMode() {
    isDark.value = true;
    ThemeHelper().switchTheme();
    isDark.value = false;
    update();
  }
}

class ThemeHelper {
  final _box = GetStorage();

  ThemeMode get theme => _loadThemeFromBox() ? ThemeMode.dark : ThemeMode.light;

  bool _loadThemeFromBox() => _box.read('') ?? false;

  _saveThemeToBox(bool isDarkMode) => _box.write('', isDarkMode);

  void switchTheme() {
    Get.changeThemeMode(_loadThemeFromBox() ? ThemeMode.light : ThemeMode.dark);

    _saveThemeToBox(!_loadThemeFromBox());
  }
}

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: AppColors.WHITE_COLOR,
    primaryColor: AppColors.PRIMARY_COLOR,
    primarySwatch: Colors.teal,
    brightness: Brightness.light,
    cardColor: AppColors.WHITE_COLOR,
    // textTheme: TTextTheme.lightTextTheme,
    appBarTheme: const AppBarTheme(),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(),
    elevatedButtonTheme:
        ElevatedButtonThemeData(style: ElevatedButton.styleFrom()),
  );
  static ThemeData darkTheme = ThemeData(
    scaffoldBackgroundColor: AppColors.BLACK,
    primaryColor: AppColors.PRIMARY_COLOR_LIGHT,
    primarySwatch: Colors.teal,
    brightness: Brightness.dark,
    // textTheme: TTextTheme.darkTextTheme,
    appBarTheme: const AppBarTheme(),
    cardColor: const Color(0xff2f3e46),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(),
    elevatedButtonTheme:
        ElevatedButtonThemeData(style: ElevatedButton.styleFrom()),
  );
}

// class TTextTheme {
//   static TextTheme lightTextTheme = TextTheme(
//     headline1: TextStyle(
//         color: blackOnPrimary,
//         fontSize: 24,
//         fontFamily: Weights.londrinaRegular),
//     headline2: TextStyle(
//         color: blackOnPrimary,
//         fontSize: 22,
//         fontFamily: Weights.londrinaRegular),
//     headline3: TextStyle(
//         color: blackOnPrimary,
//         fontSize: 20,
//         fontFamily: Weights.londrinaRegular),
//     headline4: TextStyle(
//         color: blackOnPrimary, fontSize: 18, fontFamily: Weights.londrinaLight),
//     headline5: TextStyle(
//         color: blackOnPrimary, fontSize: 16, fontFamily: Weights.londrinaLight),
//     headline6: TextStyle(
//         color: blackOnPrimary, fontSize: 10, fontFamily: Weights.londrinaLight),
//
//     //subtitle2: GoogleFonts.poppins(color: Colors.deepPurple, fontSize: 24),
//   );
//   static TextTheme darkTextTheme = TextTheme(
//     headline1: TextStyle(
//         color: whiteOnPrimary,
//         fontSize: 24,
//         fontFamily: Weights.londrinaRegular),
//     headline2: TextStyle(
//         color: whiteOnPrimary,
//         fontSize: 22,
//         fontFamily: Weights.londrinaRegular),
//     headline3: TextStyle(
//         color: whiteOnPrimary,
//         fontSize: 20,
//         fontFamily: Weights.londrinaRegular),
//     headline4: TextStyle(
//         color: whiteOnPrimary, fontSize: 18, fontFamily: Weights.londrinaLight),
//     headline5: TextStyle(
//         color: whiteOnPrimary, fontSize: 16, fontFamily: Weights.londrinaLight),
//     headline6: TextStyle(
//         color: whiteOnPrimary, fontSize: 10, fontFamily: Weights.londrinaLight),
//   );
// }
