// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
//
// import '../../../utils/Fonts/AppDimensions.dart';
// import '../../../utils/Themes/AppColors.dart';
// import '../../../utils/constants/app_images.dart';
//
// Widget paymentCard(
//     {required String value, Widget? trailing, bool defaultCard = false}) {
//   return ListTile(
//     contentPadding: EdgeInsets.zero,
//     leading: SvgPicture.asset(
//       AppImages.debitcardIcon,
//       height: 20,
//     ),
//     title: RichText(
//       text: TextSpan(
//           text: value == "Add card" ? '${value}'.tr : '****$value',
//           style: TextStyle(
//               color: AppColors.BLACK, fontSize: AppDimensions.FONT_SIZE_14),
//           children: [
//             TextSpan(
//                 text: defaultCard == true ? ' (${'default'.tr})' : '',
//                 style: TextStyle(
//                     color: AppColors.GRAY,
//                     fontSize: AppDimensions.FONT_SIZE_14))
//           ]),
//     ),
//
//     //  AppText(
//     //     text: '****$value',
//     //     size: AppDimensions.FONT_SIZE_16,
//     //     fontFamily: Weights.medium),
//     trailing: trailing,
//   );
// }
