import 'package:get/get.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
import 'package:truck_dropp/app_modules/auth/controller/auth_controller.dart';
import '../../../../Utils/Loader/app_loader.dart';

class MainAuthScreen extends StatefulWidget {
  MainAuthScreen({Key? key}) : super(key: key);

  @override
  State<MainAuthScreen> createState() => _MainAuthScreenState();
}

class _MainAuthScreenState extends State<MainAuthScreen> {
  @override
  void initState() {
    // Set to Login mode by default
    authController.isFromLogin.value = true;
    setState(() {});
    super.initState();
  }

  var authController = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: AppPaddings.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                vSizedBox(height: Get.height * 0.06),

                // Welcome Text
                AppText(
                  text: 'Welcome Back!',
                  maxLines: 2,
                  textAlign: TextAlign.start,
                  overflow: TextOverflow.ellipsis,
                  size: 32,
                  fontWeight: FontWeight.w700,
                ),
                vSizedBox(height: 8),
                AppText(
                  text: 'Sign in to your account',
                  maxLines: 2,
                  textAlign: TextAlign.start,
                  color: AppColors.TH_GREY_COLOR,
                  size: 16,
                  fontWeight: FontWeight.w400,
                ),

                vSizedBox(height: 40),

                // Email Field
                AppTextField(
                  borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                  hint: 'Email',
                  controller: authController.emailController,
                  // keyboardType: TextInputType.emailAddress,
                ),
                vSizedBox(height: 16),

                // Password Field
                Obx(() {
                  return AppTextField(
                    borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                    hint: 'Password',
                    obscureText: authController.obscureText.value,
                    isSuffix: true,
                    suffixIcon: IconButton(
                      onPressed: () {
                        authController.updateObsecure();
                      },
                      icon: Icon(
                        authController.obscureText.isTrue
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                    controller: authController.passwordController,
                  );
                }),
                vSizedBox(height: 12),

                // Forgot Password Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {
                        //   Get.toNamed(Routes.forgotPassword);
                      },
                      child: AppText(
                        text: 'Forgot Password?',
                        size: 14,
                        color: AppColors.PRIMARY_COLOR,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                vSizedBox(height: 32),

                // Sign In Button
                Obx(() {
                  return authController.isLoading.isTrue
                      ? customLoader(AppColors.PRIMARY_COLOR)
                      : AppButton(
                          paddingButton: 1,
                          isCenter: true,
                          buttonWidth: Get.width,
                          buttonRadius: BorderRadius.circular(16),
                          buttonName: 'Sign In',
                          buttonColor: AppColors.PRIMARY_COLOR,
                          textColor: AppColors.WHITE_COLOR,
                          onTap: () {
                            // Login Validation
                            if (authController.emailController.text
                                .trim()
                                .isEmpty) {
                              appToastView(title: 'Email is required');
                            } else if (!GetUtils.isEmail(
                                authController.emailController.text.trim())) {
                              appToastView(title: "Enter valid email");
                            } else if (authController.passwordController.text
                                .trim()
                                .isEmpty) {
                              appToastView(title: 'Password is required');
                            } else {
                              authController.loginUser(
                                authController.emailController.text,
                              );
                            }
                          },
                        );
                }),

                vSizedBox(height: 24),

                // Divider
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        color: AppColors.TH_GREY_COLOR.withOpacity(0.3),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AppText(
                        text: 'Or continue with',
                        size: 14,
                        color: AppColors.TH_GREY_COLOR,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: AppColors.TH_GREY_COLOR.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
                vSizedBox(height: 24),

                // ✅ APPLE SIGN IN BUTTON (REQUIRED - Must be first)
                GetPlatform.isIOS
                    ? Obx(() {
                        return authController.isGoogleLoading.isTrue
                            ? const SizedBox.shrink()
                            : _buildSocialButton(
                                icon: AppImages.appleSvg,
                                label: 'Sign in with Apple',
                                onTap: () {
                                  if (!authController.isLoading.isTrue) {
                                    authController.loginWithApple();
                                  }
                                },
                              );
                      })
                    : const SizedBox.shrink(),

                GetPlatform.isIOS
                    ? vSizedBox(height: 12)
                    : const SizedBox.shrink(),

                // Google Sign In Button
                Obx(() {
                  return authController.isGoogleLoading.isTrue
                      ? customLoader(AppColors.PRIMARY_COLOR)
                      : _buildSocialButton(
                          icon: AppImages.googleSvg,
                          label: 'Sign in with Google',
                          onTap: () {
                            if (!authController.isLoading.isTrue) {
                              authController.signInWithGoogle();
                            }
                          },
                        );
                }),

                vSizedBox(height: 32),

                // Sign Up Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText(
                      text: "Don't have an account? ",
                      size: 14,
                      color: AppColors.TH_GREY_COLOR,
                      fontWeight: FontWeight.w400,
                    ),
                    GestureDetector(
                      onTap: () {
                        authController.isFromLogin.value = false;
                        authController.emailController.clear();
                        authController.passwordController.clear();
                        Get.toNamed('enterPhone');
                      },
                      child: AppText(
                        text: 'Sign Up',
                        size: 15,
                        color: AppColors.PRIMARY_COLOR,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),

                vSizedBox(height: 16),

                // ✅ SKIP/GUEST ACCESS BUTTON (REQUIRED by Apple)
                // Center(
                //   child: TextButton(
                //     onPressed: () {
                //       // Navigate to main app without login
                //       Get.offAll(CustomBottomNavBar());
                //     },
                //     child: AppText(
                //       text: 'Continue as Guest',
                //       size: 16,
                //       color: AppColors.TH_GREY_COLOR,
                //       fontWeight: FontWeight.w600,
                //       decoration: TextDecoration.underline,
                //     ),
                //   ),
                // ),

                vSizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Social Login Button Widget
  Widget _buildSocialButton({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.TH_GREY_COLOR.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: AppButton(
        isIcon: true,
        iconImage: icon,
        buttonWidth: Get.width,
        buttonName: label,
        buttonRadius: BorderRadius.circular(16),
        buttonColor: AppColors.WHITE_COLOR,
        borderColor: AppColors.TH_GREY_COLOR.withOpacity(0.2),
        textColor: AppColors.BLACK,
        onTap: onTap,
      ),
    );
  }
}
