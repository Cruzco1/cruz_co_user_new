import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';

import '../../../../utils/Widgets/primary_app_bar.dart';
import '../../../../utils/home_app_bar.dart';
import '../../controller/auth_controller.dart';
import '../../forgot_password/view/forgot_password_view.dart';

class EnterPhoneScreen extends StatelessWidget {
  EnterPhoneScreen({Key? key}) : super(key: key);
  final authController = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      body: Column(
        children: [
          PrimaryAppBarHome(
            isPrefix: true,
            prefixColor: AppColors.BLACK,
            appBarColor: AppColors.WHITE_COLOR,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: AppPaddings.horizontal,
                child: Obx(() {
                  // Check if it's Login or Signup
                  bool isLogin = authController.isFromLogin.value;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      vSizedBox(),
                      AppText(
                          text: isLogin ? 'Welcome Back!' : 'Create Account',
                          size: 22,
                          fontWeight: FontWeight.w600),
                      AppText(
                          text: isLogin
                              ? 'Sign in to your account'
                              : 'Fill in your details to get started',
                          size: 14,
                          fontWeight: FontWeight.w400),
                      vSizedBox(height: Get.height * 0.02),
                      Column(
                        children: [
                          // ========== SIGNUP FIELDS ==========
                          if (!isLogin) ...[
                            // First Name & Last Name
                            Row(
                              children: [
                                Expanded(
                                    child: AppTextField(
                                  borderRadius:
                                      AppBorderRadius.BORDER_RADIUS_05,
                                  hint: 'first_name'.tr,
                                  controller: authController.firsNameController,
                                )),
                                hSizedBox(),
                                Expanded(
                                    child: AppTextField(
                                  borderRadius:
                                      AppBorderRadius.BORDER_RADIUS_05,
                                  hint: 'last_name'.tr,
                                  controller: authController.lastNameController,
                                )),
                              ],
                            ),
                            vSizedBox(),
                          ],

                          // Email Field (Both Login & Signup)
                          AppTextField(
                            borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                            hint: 'email'.tr,
                            controller: authController.emailController,
                            //  keyboardType: TextInputType.emailAddress,
                          ),
                          vSizedBox(),

                          // Phone Number (Only for Signup)
                          if (!isLogin) ...[
                            Localizations.override(
                                context: context,
                                locale: const Locale('en', 'US'),
                                child: Container(
                                  decoration: BoxDecoration(
                                      color: AppColors.WHITE_COLOR,
                                      border: Border.all(color: AppColors.GRAY),
                                      borderRadius:
                                          AppBorderRadius.BORDER_RADIUS_05),
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 14.0),
                                    child: InternationalPhoneNumberInput(
                                      textStyle:
                                          TextStyle(color: AppColors.BLACK),
                                      cursorColor: AppColors.PRIMARY_COLOR,
                                      onInputChanged: (PhoneNumber number) {
                                        authController.updateUserPhone(
                                            number.phoneNumber.toString());
                                        debugPrint(number.phoneNumber);
                                      },
                                      onInputValidated: (bool value) {
                                        debugPrint(value.toString());
                                      },
                                      selectorTextStyle: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                      selectorConfig: const SelectorConfig(
                                        selectorType:
                                            PhoneInputSelectorType.BOTTOM_SHEET,
                                      ),
                                      initialValue: PhoneNumber(
                                        isoCode: 'US',
                                        phoneNumber: authController
                                            .enterPhoneController.text,
                                      ),
                                      ignoreBlank: false,
                                      autoValidateMode:
                                          AutovalidateMode.disabled,
                                      textFieldController:
                                          authController.enterPhoneController,
                                      formatInput: true,
                                      spaceBetweenSelectorAndTextField: 0,
                                      keyboardType: const TextInputType
                                          .numberWithOptions(),
                                      inputBorder: InputBorder.none,
                                      inputDecoration: InputDecoration(
                                        hintText: 'phone'.tr,
                                        hintStyle: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                        fillColor: Colors.white,
                                        filled: true,
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                      onSaved: (PhoneNumber number) {
                                        debugPrint('On Saved: $number');
                                      },
                                    ),
                                  ),
                                )),
                            vSizedBox(height: Get.height * 0.02),
                          ],

                          // Password Field
                          Localizations.override(
                              context: context,
                              locale: const Locale('en', 'US'),
                              child: Obx(() {
                                return AppTextField(
                                  borderRadius:
                                      AppBorderRadius.BORDER_RADIUS_05,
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
                          vSizedBox(height: Get.height * 0.02),

                          // Confirm Password (Only for Signup)
                          if (!isLogin) ...[
                            Localizations.override(
                                context: context,
                                locale: const Locale('en', 'US'),
                                child: Obx(() {
                                  return AppTextField(
                                    borderRadius:
                                        AppBorderRadius.BORDER_RADIUS_05,
                                    hint: 'confirm_password'.tr,
                                    obscureText:
                                        authController.obscureTextConf.value,
                                    isSuffix: true,
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        authController
                                            .updateObsecureConfirmPassword();
                                      },
                                      icon: Icon(
                                          authController.obscureTextConf.isTrue
                                              ? Icons.visibility
                                              : Icons.visibility_off),
                                    ),
                                    controller: authController
                                        .confirmPasswordController,
                                  );
                                })),
                            vSizedBox(),
                          ],

                          // Forgot Password (Only for Login)
                          if (isLogin) ...[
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
                          ],
                        ],
                      ),
                      vSizedBox(),
                    ],
                  );
                }),
              ),
            ),
          ),

          // Bottom Section
          Padding(
            padding: AppPaddings.horizontal,
            child: Column(
              children: [
                // Terms Text (Only for Signup)
                Obx(() {
                  return authController.isFromLogin.value
                      ? const SizedBox.shrink()
                      : AppText(
                          text:
                              'By signing up, you agree to our Terms & Privacy Policy',
                          size: 12,
                          textAlign: TextAlign.center,
                          color: AppColors.TH_GREY_COLOR,
                          fontWeight: FontWeight.w400);
                }),
                vSizedBox(),

                // Submit Button
                Obx(() {
                  bool isLogin = authController.isFromLogin.value;

                  return authController.isLoading.isTrue ||
                          authController.otpLoading.isTrue
                      ? customLoader(AppColors.PRIMARY_COLOR)
                      : AppButton(
                          paddingButton: 1,
                          iconImage: AppImages.phone,
                          isCenter: true,
                          buttonRadius: BorderRadius.circular(100),
                          buttonWidth: Get.width,
                          buttonName: isLogin ? 'Sign In' : 'Sign Up',
                          buttonColor: AppColors.PRIMARY_COLOR,
                          textColor: AppColors.WHITE_COLOR,
                          onTap: () {
                            if (isLogin) {
                              // Login Validation
                              if (authController.emailController.text
                                  .trim()
                                  .isEmpty) {
                                appToastView(title: 'emailReq'.tr);
                              } else if (!GetUtils.isEmail(
                                  authController.emailController.text.trim())) {
                                appToastView(title: "enterValidEmail".tr);
                              } else if (authController.passwordController.text
                                  .trim()
                                  .isEmpty) {
                                appToastView(title: 'passwordIsRequired'.tr);
                              } else {
                                authController.loginUser(
                                    authController.emailController.text);
                              }
                            } else {
                              // Signup Validation
                              if (authController.firsNameController.text.trim().isEmpty ||
                                  authController.lastNameController.text
                                      .trim()
                                      .isEmpty ||
                                  authController.emailController.text
                                      .trim()
                                      .isEmpty ||
                                  authController.passwordController.text
                                      .trim()
                                      .isEmpty ||
                                  authController.confirmPasswordController.text
                                      .trim()
                                      .isEmpty ||
                                  authController.userPhone.value == '') {
                                appToastView(title: 'allFieldsReq'.tr);
                              } else if (!GetUtils.isEmail(
                                  authController.emailController.text.trim())) {
                                appToastView(title: "enterValidEmail".tr);
                              } else if (authController.passwordController.text
                                      .trim() !=
                                  authController.confirmPasswordController.text
                                      .trim()) {
                                appToastView(title: 'enter_same_conf_pass'.tr);
                              } else {
                                authController.sendEmailOtp(
                                    authController.emailController.text);
                              }
                            }
                          });
                }),

                vSizedBox(),

                // Toggle Login/Signup
                Obx(() {
                  bool isLogin = authController.isFromLogin.value;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        text: isLogin
                            ? "Don't have an account? "
                            : "Already have an account? ",
                        size: 14,
                        color: AppColors.TH_GREY_COLOR,
                        fontWeight: FontWeight.w400,
                      ),
                      GestureDetector(
                        onTap: () {
                          // Clear all fields
                          authController.firsNameController.clear();
                          authController.lastNameController.clear();
                          authController.emailController.clear();
                          authController.passwordController.clear();
                          authController.confirmPasswordController.clear();
                          authController.enterPhoneController.clear();
                          authController.userPhone.value = '';

                          // Toggle between login and signup
                          authController.isFromLogin.value = !isLogin;
                        },
                        child: AppText(
                          text: isLogin ? 'Sign Up' : 'Sign In',
                          size: 14,
                          color: AppColors.PRIMARY_COLOR,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  );
                }),

                vSizedBox(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
