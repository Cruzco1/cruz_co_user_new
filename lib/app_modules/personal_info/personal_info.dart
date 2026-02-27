import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/app_modules/personal_info/edit_profile_screen.dart';
import 'package:truck_dropp/app_modules/personal_info/payment_card_screen.dart';
import 'package:truck_dropp/app_modules/personal_info/setting_screen.dart';
// import 'package:truck_dropp/app_modules/personal_info/view/edit_profile_screen.dart';
// import 'package:truck_dropp/app_modules/personal_info/view/payment_card_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../Utils/app_imports/app_imports.dart';
import '../../../data/data_sources/logged_in_user_data.dart';
import '../../../utils/Widgets/warning_bottomsheet.dart';
// import '../../help/view/help_view.dart';
// import '../../settings.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'controller/profle_controller.dart';
// import '../controller/personal_info_controller.dart';

class PersonalInfo extends StatefulWidget {
  PersonalInfo({super.key});

  @override
  State<PersonalInfo> createState() => _PersonalInfoState();
}

class _PersonalInfoState extends State<PersonalInfo> {
  final controller = Get.put(PersonalInfoController());

  @override
  Widget build(BuildContext context) {
    // debugPrint(
    //     'profile image : ${LoggedInUserData.instance.profileBaseUrl! + LoggedInUserData.instance.userData!.image!}');

    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Column(
              children: [
                // Header Section with Profile
                Container(
                  width: Get.width,
                  decoration: BoxDecoration(
                    color: AppColors.PRIMARY_COLOR.withOpacity(0.12),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppPaddings.defaultPadding.horizontal,
                      vertical: 40,
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: 40),

                        Align(
                          alignment: Alignment.center,
                          child: Stack(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                    bottom: 8.0, right: 8),
                                child: Obx(() {
                                  return controller.profileImage
                                          .contains('cache')
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(60),
                                          child: Image.file(
                                            File(controller.profileImage.value),
                                            width: Get.height * 0.15,
                                            height: Get.height * 0.15,
                                            fit: BoxFit.fill,
                                          ),
                                        )
                                      : AppCacheImageView(
                                          borderRadius: 60,
                                          imageUrl: (LoggedInUserData
                                                      .instance
                                                      .userData
                                                      ?.image
                                                      ?.isNotEmpty ??
                                                  false)
                                              ? ApiConstant.imageBaseUrl +
                                                  LoggedInUserData
                                                      .instance.userData!.image!
                                              : 'https://upload.wikimedia.org/wikipedia/commons/7/7c/Profile_avatar_placeholder_large.png',
                                          width: Get.height * 0.15,
                                          height: Get.height * 0.15,
                                          isProfile: true,
                                        );
                                }),
                              ),
                              Positioned(
                                right: 10,
                                bottom: 10,
                                child: InkWell(
                                  onTap: () {
                                    Get.bottomSheet(pickImageWidget(
                                      onGalleryTap: () async {
                                        var image =
                                            await controller.pickImage(false);
                                        if (image != '') {
                                          controller.profileImage.value = image;
                                        }
                                        Get.back();
                                      },
                                      onCameraTap: () async {
                                        var image =
                                            await controller.pickImage(true);
                                        if (image != '') {
                                          controller.profileImage.value = image;
                                        }
                                        Get.back();
                                      },
                                    ));
                                  },
                                  child: CircleAvatar(
                                    radius: 14,
                                    backgroundColor: AppColors.WHITE_COLOR,
                                    child: CircleAvatar(
                                      radius: 12,
                                      backgroundColor: AppColors.PRIMARY_COLOR,
                                      child: Icon(Icons.edit,
                                          size: 16,
                                          color: AppColors.WHITE_COLOR),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                        SizedBox(height: 10),

                        // User Name
                        AppText(
                          text: LoggedInUserData.instance.userData!.firstName
                                  .toString() +
                              LoggedInUserData.instance.userData!.lastName
                                  .toString(),
                          color: AppColors.BLACK,
                          fontWeight: FontWeight.bold,
                          size: AppDimensions.FONT_SIZE_20,
                        ),
                        SizedBox(height: 5),

                        // Email
                        AppText(
                          text: LoggedInUserData.instance.userData!.email
                              .toString(),
                          color: AppColors.BLACK.withOpacity(0.8),
                          size: AppDimensions.FONT_SIZE_14,
                        ),
                      ],
                    ),
                  ),
                ),

                // Menu Items Section
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: AppPaddings.defaultPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 12),

                          // General Section
                          AppText(
                            text: "Personal",
                            fontWeight: FontWeight.w600,
                            size: AppDimensions.FONT_SIZE_18,
                            color: AppColors.BLACK,
                          ),
                          SizedBox(height: 15),

                          _buildMenuItem(
                            icon: Icons.person_outline,
                            title: "Personal Information",
                            onTap: () {
                              Get.to(EditProfileScreen());
                              // Navigate to personal information
                            },
                          ),
                          _buildMenuItem(
                            icon: Icons.payment_outlined,
                            title: "Payment Method",
                            onTap: () {
                              Get.to(() => UserPaymentCards());
                              // Navigate to payment method
                            },
                          ),

                          // Support Section

                          AppText(
                            text: "General",
                            fontWeight: FontWeight.w600,
                            size: AppDimensions.FONT_SIZE_18,
                            color: AppColors.BLACK,
                          ),

                          _buildMenuItem(
                            icon: Icons.privacy_tip_outlined,
                            title: "Privacy Policy",
                            onTap: () {
                              Get.to(() => WebViewScreen(
                                    title: "Privacy Policy",
                                    url:
                                        "https://cruzcoservices.com/privacy-policy/",
                                  ));
                            },
                          ),
                          _buildMenuItem(
                            icon: Icons.description_outlined,
                            title: "Terms and Conditions",
                            onTap: () {
                              Get.to(() => WebViewScreen(
                                    title: "Terms & Conditions",
                                    url:
                                        "https://cruzcoservices.com/terms-of-use/",
                                  ));
                            },
                          ),
                          AppText(
                            text: "Support",
                            fontWeight: FontWeight.w600,
                            size: AppDimensions.FONT_SIZE_18,
                            color: AppColors.BLACK,
                          ),
                          SizedBox(height: 15),

                          // _buildMenuItem(
                          //   icon: Icons.help_outline,
                          //   title: "Help",
                          //   onTap: () {
                          //     //      Get.to(() => const HelpView());
                          //     // Navigate to help
                          //   },
                          // ),
                          _buildMenuItem(
                            icon: Icons.settings_outlined,
                            title: "Setting",
                            onTap: () {
                              Get.to(SettingScreen());
                              // Navigate to rate
                            },
                          ),

                          // _buildMenuItem(
                          //   icon: Icons.person_add_outlined,
                          //   title: "Invite Friends",
                          //   onTap: () {
                          //     // Navigate to invite friends
                          //   },
                          // ),
                          _buildMenuItem(
                            icon: Icons.logout,
                            title: "Sign out",
                            onTap: () {
                              Get.bottomSheet(warningBottomSheet(
                                  title: 'sure_to_logout'.tr,
                                  isDescription: false,
                                  confirmTap: () async {
                                    await storageBox
                                        .remove(StorageConstants.loggedInData);
                                    LoggedInUserData.instance.userData = null;
                                    await FirebaseAuth.instance.signOut();
                                    Get.offAllNamed(Routes.mainAuthScreen);
                                  },
                                  cancelTap: () {
                                    Get.back();
                                  }));
                              // Handle sign out
                            },
                            showArrow: false,
                            isSignOut: true,
                          ),
                          // _buildMenuItem(
                          //   icon: Icons.logout,
                          //   title: "Delete Account",
                          //   onTap: () {
                          //     Get.bottomSheet(warningBottomSheet(
                          //         title: 'sure_to_delete'.tr,
                          //         isDescription: false,
                          //         confirmTap: () async {
                          //           controller.deleteUserAccount();
                          //           // await storageBox
                          //           //     .remove(StorageConstants.loggedInData);
                          //           // LoggedInUserData.instance.userData = null;
                          //           // await FirebaseAuth.instance.signOut();
                          //           // Get.offAllNamed(Routes.mainAuthScreen);
                          //         },
                          //         cancelTap: () {
                          //           Get.back();
                          //         }));
                          //     // Handle sign out
                          //   },
                          //   showArrow: false,
                          //   isSignOut: true,
                          // ),
                          // InkWell(
                          //   onTap: () async {
                          //     if (!isLoggedIn) {
                          //       await storageBox.remove(StorageConstants.loginRoutes);
                          //       Get.offAllNamed(Routes.mainAuthScreen);
                          //     } else {
                          //       Get.bottomSheet(warningBottomSheet(
                          //         title: 'sure_to_delete_account'.tr,
                          //         isDescription: false,
                          //         confirmTap: () async {
                          //           // await storageBox
                          //           //     .remove(StorageConstants.loggedInData);
                          //           // LoggedInUserData.instance.userData = null;
                          //           // await FirebaseAuth.instance.signOut();
                          //           foodController.deleteUserAccount();
                          //           //   Get.offAllNamed(Routes.mainAuthScreen);
                          //         },
                          //         cancelTap: () => Get.back(),
                          //       ));
                          //     }
                          //   },
                          //   child: sheetRow(
                          //       isIcon: true,
                          //       context,
                          //       Icons.delete_outline_rounded,
                          //       'delete_account'.tr),
                          // ),

                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Obx(() => controller.isLoading.value
                ? Center(
                    child: customLoader(AppColors.PRIMARY_COLOR),
                  )
                : SizedBox.shrink())
          ],
        ),
      ),
    );
  }

// Assuming these are your app constants
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool showArrow = true,
    bool isSignOut = false,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            //  color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSignOut
                      ? Colors.red.withOpacity(0.1)
                      : AppColors.PRIMARY_COLOR.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isSignOut ? Colors.red : AppColors.PRIMARY_COLOR,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: AppText(
                  text: title,
                  fontWeight: FontWeight.w500,
                  size: AppDimensions.FONT_SIZE_16,
                  color: isSignOut ? Colors.red : AppColors.BLACK,
                ),
              ),
              if (showArrow)
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey[400],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget pickImageWidget({
  VoidCallback? onCameraTap,
  VoidCallback? onGalleryTap,
}) {
  return Container(
    decoration: BoxDecoration(
      color: AppColors.WHITE_COLOR,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(10),
        topRight: Radius.circular(10),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.only(top: 20.0, bottom: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            text: 'choose_one_please'.tr,
            size: 20,
            fontWeight: FontWeight.w500,
          ),
          SizedBox(
            height: Get.height * 0.04,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              GestureDetector(
                onTap: onGalleryTap,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.photo_library,
                      color: AppColors.PRIMARY_COLOR,
                      size: 40,
                    ),
                    AppText(
                        text: "Gallery".tr,
                        size: 16,
                        fontWeight: FontWeight.w500),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onCameraTap,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.photo_camera,
                      color: AppColors.PRIMARY_COLOR,
                      size: 40,
                    ),
                    AppText(
                        text: 'Camera'.tr,
                        size: 16,
                        fontWeight: FontWeight.w500),
                  ],
                ),
              ),
            ],
          ),
          vSizedBox(),
        ],
      ),
    ),
  );
}

// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';

class WebViewScreen extends StatefulWidget {
  final String title;
  final String url;

  const WebViewScreen({
    Key? key,
    required this.title,
    required this.url,
  }) : super(key: key);

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController controller;
  bool isLoading = true;
  double loadingProgress = 0.0;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              isLoading = true;
            });
          },
          onProgress: (int progress) {
            setState(() {
              loadingProgress = progress / 100;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text('Error loading page: ${error.description}')),
            );
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.teal,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),

          // Loading indicator
          if (isLoading)
            Container(
              color: Colors.white,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.teal,
                      value: loadingProgress > 0 ? loadingProgress : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      loadingProgress > 0
                          ? '${(loadingProgress * 100).toInt()}%'
                          : 'Loading...',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Progress bar at top
          if (isLoading && loadingProgress > 0)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                value: loadingProgress,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                minHeight: 3,
              ),
            ),
        ],
      ),
    );
  }
}
