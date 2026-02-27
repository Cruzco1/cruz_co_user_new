import 'package:get/get.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
import 'package:truck_dropp/utils/Widgets/primary_app_bar.dart';

import '../../controller/auth_controller.dart';
import '../../forgot_password/view/forgot_password_view.dart';

class LoginScreen extends StatelessWidget {
  final authController = Get.put(AuthController());

  LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      text: 'welcome_text'.tr,
                      size: 22,
                      fontWeight: FontWeight.w600),
                  vSizedBox(height: Get.height * 0.01),
                  Wrap(
                    children: [
                      AppText(
                          text: "loginContinue".tr,
                          size: 16,
                          fontWeight: FontWeight.w400),
                    ],
                  ),
                  vSizedBox(),
                  vSizedBox(),
                  vSizedBox(),
                  Localizations.override(
                      context: context,
                      locale: const Locale('en', 'US'),
                      child: Obx(() {
                        return AppTextField(
                          borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                          hint: 'Password'.tr,
                          obscureText: authController.obscureText.value,
                          isSuffix: true,
                          suffixIcon: IconButton(
                            onPressed: () {
                              authController.updateObsecure();
                            },
                            icon: Icon(authController.obscureText.isTrue
                                ? Icons.visibility
                                : Icons.visibility_off),
                          ),
                          controller: authController.passwordController,
                        );
                      })),
                  vSizedBox(height: Get.height * 0.01),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Get.to(ForgotPassword());
                        },
                        child: AppText(
                            text: 'forgotPassword'.tr,
                            size: 16,
                            color: AppColors.PRIMARY_COLOR,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  vSizedBox(),
                  vSizedBox(height: Get.height * 0.03),
                  Obx(() {
                    return authController.isLoading.isTrue
                        ? customLoader(AppColors.PRIMARY_COLOR)
                        : AppButton(
                            paddingButton: 1,
                            iconImage: AppImages.phone,
                            buttonRadius: BorderRadius.circular(100),
                            isCenter: true,
                            buttonWidth: Get.width,
                            buttonName: 'login'.tr,
                            buttonColor: AppColors.PRIMARY_COLOR,
                            textColor: AppColors.WHITE_COLOR,
                            onTap: () {
                         //     authController.loginUser();
                              // Get.toNamed(Routes.dashBoard);
                              // Get.toNamed('enableLocation');
                            });
                  }),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppText(
                            text: "don'tHaveAccount".tr,
                            size: 16,
                            fontWeight: FontWeight.w400),
                        hSizedBox(width: Get.width * 0.02),
                        GestureDetector(
                          onTap: () {
                            Get.toNamed(Routes.signUp);
                          },
                          child: AppText(
                              text: 'signUp'.tr,
                              size: 16,
                              color: AppColors.PRIMARY_COLOR,
                              underLine: TextDecoration.underline,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  vSizedBox(height: Get.height * 0.01),
                  Row(
                    children: [
                      Expanded(
                          child: Divider(
                        color: AppColors.LIGHT_GREY_COLOR,
                      )),
                      AppText(
                          text: 'continue_with'.tr,
                          size: 16,
                          fontWeight: FontWeight.w400),
                      Expanded(
                          child: Divider(
                        color: AppColors.LIGHT_GREY_COLOR,
                      ))
                    ],
                  ),
                  vSizedBox(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // GetPlatform.isIOS
                      //     ? const SizedBox.shrink()
                      //     :
                      SocialLoginButton(
                          onTap: () {
                            authController.signInWithGoogle();
                          },
                          imagePath: AppImages.googleSvg),
                      GetPlatform.isAndroid
                          ? const SizedBox.shrink()
                          : hSizedBox(),
                      GetPlatform.isAndroid
                          ? const SizedBox.shrink()
                          : SocialLoginButton(
                              onTap: () {
                                authController.loginWithApple();
                              },
                              imagePath: AppImages.appleSvg),
                      // SocialLoginButton(
                      //   onTap: () {
                      //     authController.loginWithApple();
                      //   },
                      //   imagePath: AppImages.facebookSvg,
                      // ),
                    ],
                  ),
                ],
              ),
            ),
          ))
        ],
      ),
    );
  }
}

class SocialLoginButton extends StatelessWidget {
  VoidCallback? onTap;
  String? imagePath;
  SocialLoginButton({required this.onTap, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        // width: Get.width,
        decoration: BoxDecoration(
          color: AppColors.WHITE_COLOR,
          boxShadow: [
            BoxShadow(
                spreadRadius: 1,
                blurRadius: 2,
                color: AppColors.GRAY.withOpacity(0.1))
          ],
          borderRadius: AppBorderRadius.BORDER_RADIUS_05,
        ),
        padding: EdgeInsets.all(14),
        child: SvgPicture.asset(
          imagePath!,
          // width: Get.width * .0,
        ),
      ),
    );
  }
}
