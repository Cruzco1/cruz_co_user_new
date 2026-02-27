import 'package:get/get.dart';

import '../../../../../Utils/Loader/app_loader.dart';
import '../../../../../Utils/app_imports/app_imports.dart';
import '../../../../../utils/Widgets/customSnakbar.dart';
import '../../../../utils/Widgets/primary_app_bar.dart';
import '../../controller/auth_controller.dart';

class NewPasswordView extends StatelessWidget {
  final controller = Get.put(AuthController());
  NewPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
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
                  vSizedBox(),
                  AppText(
                      text: 'create_new_pass'.tr,
                      size: 22,
                      fontWeight: FontWeight.w600),
                  vSizedBox(height: Get.height * 0.01),
                  Wrap(
                    children: [
                      AppText(
                          text: "enter_pass".tr,
                          size: 16,
                          fontWeight: FontWeight.w400),
                    ],
                  ),
                  vSizedBox(height: Get.height * 0.05),
                  Obx(() {
                    return AppTextField(
                      borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                      hint: 'Password'.tr,
                      controller: controller.passwordController,
                      obscureText: controller.obscureText.value,
                      isSuffix: true,
                      suffixIcon: IconButton(
                        onPressed: () {
                          controller.updateObsecure();
                        },
                        icon: Icon(controller.obscureText.isTrue
                            ? Icons.visibility
                            : Icons.visibility_off),
                      ),
                    );
                  }),
                  vSizedBox(height: Get.height * 0.02),
                  Obx(() {
                    return AppTextField(
                      borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                      hint: 'confirm_password'.tr,
                      controller: controller.confirmPasswordController,
                      obscureText: controller.obscureTextConf.value,
                      isSuffix: true,
                      suffixIcon: IconButton(
                        onPressed: () {
                          controller.updateObsecureConfirmPassword();
                        },
                        icon: Icon(controller.obscureTextConf.isTrue
                            ? Icons.visibility
                            : Icons.visibility_off),
                      ),
                    );
                  }),
                  vSizedBox(height: Get.height * 0.06),
                  Obx(() {
                    return controller.isLoading.isTrue
                        ? customLoader(AppColors.PRIMARY_COLOR)
                        : AppButton(
                            paddingButton: 1,
                            iconImage: AppImages.phone,
                            isCenter: true,
                            buttonWidth: Get.width,
                            buttonName: 'continue'.tr,
                            buttonColor: AppColors.PRIMARY_COLOR,
                            textColor: AppColors.WHITE_COLOR,
                            buttonRadius: AppBorderRadius.BORDER_RADIUS_100,
                            onTap: () {
                              if (controller.passwordController.text.isEmpty ||
                                  controller
                                      .confirmPasswordController.text.isEmpty) {
                                customSnackBar(title: 'fill_all_fields'.tr);
                              } else if (controller.passwordController.text !=
                                  controller.confirmPasswordController.text) {
                                customSnackBar(
                                    title: 'enter_same_conf_pass'.tr);
                              } else {
                                controller.resetPassword();
                              }
                            });
                  }),
                ],
              ),
            ),
          ))
        ],
      ),
    );
  }
}
