import 'package:get/get.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';

import '../../../../utils/Widgets/primary_app_bar.dart';
import '../../controller/auth_controller.dart';
import '../../login/view/login.dart';

class SignUpScreen extends StatelessWidget {
  final authController = Get.put(AuthController());

  SignUpScreen({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: true,
      child: Scaffold(
        body: Column(
          children: [
            PrimaryAppBarr(
              isPrefix: true,
              isImage: false,
              centerText: 'lunchbox'.tr,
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
                            text: 'enter_info'.tr,
                            size: 16,
                            fontWeight: FontWeight.w400),
                      ],
                    ),
                    vSizedBox(),
                    Row(
                      children: [
                        Expanded(
                            child: AppTextField(
                          borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                          hint: 'first_name'.tr,
                          controller: authController.firsNameController,
                        )),
                        hSizedBox(),
                        Expanded(
                            child: AppTextField(
                          borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                          hint: 'last_name'.tr,
                          controller: authController.lastNameController,
                        )),
                      ],
                    ),
                    vSizedBox(),
                    AppTextField(
                      borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                      hint: 'email'.tr,
                      controller: authController.emailController,
                    ),
                    vSizedBox(),
                    Obx(() {
                      return Localizations.override(
                          context: context,
                          locale: const Locale('en', 'US'),
                          child: AppTextField(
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
                          ));
                    }),
                    vSizedBox(),
                    Obx(() {
                      return Localizations.override(
                          context: context,
                          locale: const Locale('en', 'US'),
                          child: AppTextField(
                            borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                            hint: 'confirm_password'.tr,
                            obscureText: authController.obscureTextConf.value,
                            isSuffix: true,
                            suffixIcon: IconButton(
                              onPressed: () {
                                authController.updateObsecureConfirmPassword();
                              },
                              icon: Icon(authController.obscureTextConf.isTrue
                                  ? Icons.visibility
                                  : Icons.visibility_off),
                            ),
                            controller:
                                authController.confirmPasswordController,
                          ));
                    }),
                    vSizedBox(),
                    Container(
                      height: Get.height * 0.1,
                      width: Get.width,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: Get.width * 0.45,
                            height: Get.height * 0.1,
                            child: Obx(() => ListTile(
                                  title: Text('Male'.tr),
                                  leading: Radio(
                                    activeColor: AppColors.PRIMARY_COLOR,
                                    value: 'Male',
                                    groupValue:
                                        authController.selectedGender.value,
                                    onChanged: (value) {
                                      authController.selectedGender.value =
                                          value!;
                                    },
                                  ),
                                )),
                          ),
                          Container(
                            width: Get.width * 0.45,
                            height: Get.height * 0.1,
                            child: Obx(() => ListTile(
                                  title: Text('Female'.tr),
                                  leading: Radio(
                                    activeColor: AppColors.PRIMARY_COLOR,
                                    value: 'Female',
                                    groupValue:
                                        authController.selectedGender.value,
                                    onChanged: (value) {
                                      authController.selectedGender.value =
                                          value!;
                                    },
                                  ),
                                )),
                          ),
                        ],
                      ),
                    ),
                    vSizedBox(height: Get.height * 0.03),
                    Obx(() {
                      return authController.isLoading.isTrue
                          ? customLoader(AppColors.PRIMARY_COLOR)
                          : AppButton(
                              paddingButton: 1,
                              iconImage: AppImages.phone,
                              isCenter: true,
                              buttonWidth: Get.width,
                              buttonName: 'sign_up'.tr,
                              buttonRadius: BorderRadius.circular(100),
                              buttonColor: AppColors.PRIMARY_COLOR,
                              textColor: AppColors.WHITE_COLOR,
                              onTap: () {
                                authController.registerUser();
                                // Get.toNamed('enableLocation');
                              });
                    }),
                    // const SizedBox.shrink(),
                    vSizedBox(height: Get.height * 0.02),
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
                    vSizedBox(height: Get.height * 0.02),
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
                        hSizedBox(),
                        GetPlatform.isAndroid
                            ? const SizedBox.shrink()
                            : SocialLoginButton(
                                onTap: () {
                                  authController.loginWithApple();
                                },
                                imagePath: AppImages.appleSvg),
                        // hSizedBox(),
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
      ),
    );
  }
}
