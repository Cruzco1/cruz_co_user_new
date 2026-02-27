// import 'package:get/get.dart';

// import '../../../../../Utils/Loader/app_loader.dart';
// import '../../../../../Utils/app_imports/app_imports.dart';
// import '../../../../utils/Widgets/primary_app_bar.dart' show PrimaryAppBarr;
// import '../../controller/auth_controller.dart';

// class ForgotPassword extends StatelessWidget {
//   final controller = Get.put(AuthController());

//   ForgotPassword({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.WHITE_COLOR,
//       body: Column(
//         children: [
//           PrimaryAppBarr(
//             isImage: false,
//             isPrefix: true,
//             centerText: 'lunchbox'.tr,
//             prefixColor: AppColors.BLACK,
//             appBarColor: AppColors.TRANSPARENT_COLOR,
//           ),
//           Expanded(
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   Padding(
//                     padding: AppPaddings.horizontal,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         vSizedBox(),
//                         AppText(
//                           color: AppColors.BLACK,
//                           text: 'enter_valid_email'.tr,
//                           size: 22,
//                           fontWeight: FontWeight.w600,
//                         ),
//                         vSizedBox(height: Get.height * 0.01),
//                         AppText(
//                             color: AppColors.BLACK,
//                             text: 'enter_valid_email_to_recover'.tr,
//                             size: 16,
//                             fontWeight: FontWeight.w400),
//                         vSizedBox(height: Get.height * 0.05),
//                         AppTextField(
//                           borderRadius: AppBorderRadius.BORDER_RADIUS_05,
//                           hint: 'email'.tr,
//                           controller: controller.emailController,
//                         ),
//                         vSizedBox(height: Get.height * 0.05),
//                         Obx(() {
//                           return controller.isLoading.isTrue
//                               ? customLoader(AppColors.PRIMARY_COLOR)
//                               : AppButton(
//                                   buttonRadius:
//                                       AppBorderRadius.BORDER_RADIUS_30,
//                                   buttonWidth: Get.width,
//                                   buttonName: 'Next'.tr,
//                                   textSize: AppDimensions.FONT_SIZE_18,
//                                   buttonColor: AppColors.PRIMARY_COLOR,
//                                   textColor: AppColors.WHITE_COLOR,
//                                   onTap: () {
//                                     controller.checkEmail();
//                                   });
//                         }),
//                         SizedBox(
//                           height: Get.height * 0.02,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';

import '../../../../../Utils/Loader/app_loader.dart';
import '../../../../../Utils/app_imports/app_imports.dart';
import '../../../../utils/Widgets/primary_app_bar.dart';
import '../../controller/auth_controller.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({Key? key}) : super(key: key);

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final AuthController controller = Get.put(AuthController());
  // final TextEditingController emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.WHITE_COLOR,
        body: SafeArea(
          child: Column(
            children: [
              PrimaryAppBarr(
                isImage: false,
                isPrefix: true,
                centerText: 'lunchbox'.tr,
                prefixColor: AppColors.BLACK,
                appBarColor: AppColors.TRANSPARENT_COLOR,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: AppPaddings.horizontal,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        vSizedBox(height: Get.height * 0.1),
                        _buildEmailInput(context),
                        vSizedBox(height: Get.height * 0.05),
                        Obx(() {
                          return controller.isLoading.value
                              ? customLoader(AppColors.PRIMARY_COLOR)
                              : AppButton(
                                  buttonHeight: 48,
                                  buttonRadius:
                                      AppBorderRadius.BORDER_RADIUS_30,
                                  buttonWidth: Get.width,
                                  buttonName: 'Next'.tr,
                                  textSize: AppDimensions.FONT_SIZE_18,
                                  buttonColor: AppColors.PRIMARY_COLOR,
                                  textColor: AppColors.WHITE_COLOR,
                                  onTap: () {
                                    if (controller
                                        .emailController.text.isNotEmpty) {
                                      controller.sendEmailOtpForForgotPassword(
                                          controller.emailController.text);
                                    } else {
                                      appToastView(title: 'Please enter email');
                                    }
                                  },
                                );
                        }),
                        vSizedBox(height: Get.height * 0.02),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ));
  }

  Widget _buildEmailInput(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.WHITE_COLOR,
        border: Border.all(color: AppColors.GRAY),
        borderRadius: AppBorderRadius.BORDER_RADIUS_05,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
      child: TextField(
        controller: controller.emailController,
        keyboardType: TextInputType.emailAddress,
        style: TextStyle(color: AppColors.BLACK),
        cursorColor: AppColors.PRIMARY_COLOR,
        decoration: InputDecoration(
          hintText: 'Email',
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }
}
