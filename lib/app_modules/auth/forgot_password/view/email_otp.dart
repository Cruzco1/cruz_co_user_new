import 'package:get/get.dart';
import 'package:pinput/pinput.dart';

import '../../../../../Utils/app_imports/app_imports.dart';
import '../../../../../utils/Widgets/customSnakbar.dart';
import '../../../../utils/Widgets/primary_app_bar.dart' show PrimaryAppBarr;
import '../../controller/auth_controller.dart';
import 'new_password.dart';

class EmailOtpView extends StatelessWidget {
  final controller = Get.put(AuthController());
  EmailOtpView({super.key});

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
                        text: 'enter_code'.tr,
                        size: 22,
                        fontWeight: FontWeight.w600),
                    vSizedBox(height: Get.height * 0.01),
                    Wrap(
                      children: [
                        AppText(
                            text:
                                "${'verify_code'.tr} ${controller.emailController.text}",
                            size: 16,
                            fontWeight: FontWeight.w400),
                      ],
                    ),
                    vSizedBox(height: Get.height * 0.05),
                    Pinput(
                      length: 6,
                    //  listenForMultipleSmsOnAndroid: true,
                      validator: (value) {
                        return value == controller.emailOtp.value
                            ? null
                            : 'pin_incorrect'.tr;
                      },
                      onClipboardFound: (value) {
                        debugPrint('onClipboardFound: $value');
                        // pinController.setText(value);
                      },
                      hapticFeedbackType: HapticFeedbackType.lightImpact,
                      onCompleted: (pin) {
                        if (pin.toString() ==
                            controller.checkOtp.value.toString()) {
                          controller.timer!.cancel();
                          Get.to(NewPasswordView());
                        } else {
                          customSnackBar(title: 'invalid_otp'.tr);
                        }
                        // controller.checkEmail();
                        // Get.to(NewPasswordView());
                        debugPrint('onCompleted: $pin');
                      },
                      onChanged: (value) {
                        controller.updateEmailOtpCode(value.toString());
                        debugPrint('onChanged: $value');
                      },
                      cursor: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            width: 1,
                            height: 30,
                            color: AppColors.GRAY,
                          ),
                        ],
                      ),
                    ),
                    vSizedBox(height: Get.height * 0.05),
                    AppButton(
                        paddingButton: 1,
                        iconImage: AppImages.phone,
                        isCenter: true,
                        buttonRadius: AppBorderRadius.BORDER_RADIUS_100,
                        buttonWidth: Get.width,
                        buttonName: 'continue'.tr,
                        buttonColor: AppColors.PRIMARY_COLOR,
                        textColor: AppColors.WHITE_COLOR,
                        onTap: () {
                          if (controller.emailOtp.value == '') {
                            customSnackBar(title: 'Otp required');
                            return;
                          }
                          if (controller.emailOtp.value ==
                              controller.checkOtp.value.toString()) {
                            Get.to(NewPasswordView());
                          } else {
                            customSnackBar(title: 'invalid_otp'.tr);
                          }
                        }),
                    vSizedBox(),
                    Center(child: Obx(() {
                      return RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                            text: 'not_receive_code'
                                .tr
                                .capitalizeFirst
                                .toString(),
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: Weights.regular,
                              color: AppColors.BLACK.withOpacity(0.7),
                            ),
                            children: [
                              TextSpan(
                                  text: "${controller.start.value} ",
                                  style: TextStyle(
                                    fontFamily: Weights.medium,
                                    fontSize: 14,
                                    color: AppColors.BLACK.withOpacity(0.7),
                                  )),
                              TextSpan(
                                  text: "sec".tr,
                                  style: TextStyle(
                                    fontFamily: Weights.medium,
                                    fontSize: 14,
                                    color: AppColors.BLACK.withOpacity(0.7),
                                  ))
                            ]),
                      );
                    })),
                    vSizedBox(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () {
                            controller.start.value != 0
                                ? null
                                : controller.checkEmail();
                          },
                          child: Obx(() {
                            return AppText(
                                underLine: TextDecoration.underline,
                                text: 'resend'.tr,
                                size: 16,
                                color: controller.start.value == 0
                                    ? AppColors.PRIMARY_COLOR
                                    : AppColors.GRAY,
                                fontWeight: FontWeight.w400);
                          }),
                        ),
                      ],
                    ),
                    vSizedBox(),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
