import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pinput/pinput.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';

import '../../../../utils/Widgets/primary_app_bar.dart';
// import '../../../address/controller/address_controller.dart';
import '../../controller/auth_controller.dart';

class OtpScreen extends StatelessWidget {
  OtpScreen({Key? key}) : super(key: key);
  final authController = Get.put(AuthController());
  // AuthController authController = Get.find();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      body: Column(
        children: [
          PrimaryAppBarr(
            isPrefix: true,
            isImage: false,
            centerText: 'lunchbox'.tr,
            prefixColor:
                Get.isDarkMode ? AppColors.WHITE_COLOR : AppColors.BLACK,
            isDivider: false,
            appBarColor: Theme.of(context).cardColor,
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
                            text: "${'verify_code'.tr}:",
                            size: 16,
                            fontWeight: FontWeight.w400),
                      ],
                    ),
                    Localizations.override(
                        context: context,
                        locale: const Locale('en', 'US'),
                        child: AppText(
                            text: authController.emailController.text,
                            size: 16,
                            fontWeight: FontWeight.w400)),
                    vSizedBox(height: Get.height * 0.05),
                    Localizations.override(
                        context: context,
                        locale: const Locale('en', 'US'),
                        child: Pinput(
                          length: 6,
                          controller: authController.pinPutController,
                          //   listenForMultipleSmsOnAndroid: true,
                          validator: (value) {
                            return value == authController.otpCode.value
                                ? null
                                : 'pin_incorrect'.tr;
                          },
                          onClipboardFound: (value) {
                            debugPrint('onClipboardFound: $value');
                            // pinController.setText(value);
                          },
                          hapticFeedbackType: HapticFeedbackType.lightImpact,
                          onCompleted: (pin) {
                            authController.verifyOtpEmail();
                            debugPrint('onCompleted: $pin');
                          },
                          onChanged: (value) {
                            authController.updateOtpCode(value.toString());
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
                        )),
                    vSizedBox(height: Get.height * 0.05),
                    Obx(() => authController.isLoading.isTrue
                        ? customLoader(AppColors.PRIMARY_COLOR)
                        : AppButton(
                            paddingButton: 1,
                            iconImage: AppImages.phone,
                            isCenter: true,
                            buttonWidth: Get.width,
                            buttonName: 'continue'.tr,
                            buttonRadius: BorderRadius.circular(100),
                            buttonColor: AppColors.PRIMARY_COLOR,
                            textColor: AppColors.WHITE_COLOR,
                            onTap: () {
                              // debugPrint("Continue 1");
                              // // Get.toNamed(Routes.loginScreen);
                              // if (authController.otpCode.value != '') {
                              //   debugPrint(
                              //       "Continue 2 ${authController.otpCode.value}");
                              //   authController.verifyOtp();
                              // } else {
                              //   debugPrint(
                              //       "Continue 3 ${authController.otpCode.value}");

                              //   appToastView(title: 'enterOtpPlease'.tr);
                              //   }
                            })),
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
                                  text: "${authController.start.value} ",
                                  style: TextStyle(
                                    fontFamily: Weights.medium,
                                    fontSize: 14,
                                    color: AppColors.PRIMARY_COLOR,
                                  )),
                              TextSpan(
                                  text: "sec".tr,
                                  style: TextStyle(
                                    fontFamily: Weights.medium,
                                    fontSize: 14,
                                    color: AppColors.PRIMARY_COLOR,
                                  ))
                            ]),
                      );
                    })),
                    vSizedBox(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // AppText(
                        //     text: 'not_receive_code'.tr,
                        //     size: 16,
                        //     fontWeight: FontWeight.w400),
                        // InkWell(
                        //   onTap: () {
                        //     authController.start.value != 0
                        //         ? null
                        //         : authController.sendOtp(resend: true);
                        //   },
                        //   child: Obx(() {
                        //     return AppText(
                        //         underLine: TextDecoration.underline,
                        //         text: 'resend'.tr,
                     //  main //         size: 16,
                        //         color: authController.start.value == 0
                        //             ? AppColors.PRIMARY_COLOR
                        //             : AppColors.GRAY,
                        //         fontWeight: FontWeight.w400);
                        //   }),
                        // ),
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
