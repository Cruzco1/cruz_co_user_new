import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'dart:io';

import 'package:get/get.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/app_modules/personal_info/personal_info.dart';
// import 'package:truck_dropp/app_modules/personal_info/view/personal_info_screen.dart';

import '../../../Utils/app_imports/app_imports.dart';
import '../../../data/data_sources/logged_in_user_data.dart';
import '../../utils/Widgets/primary_app_bar.dart';
import 'controller/profle_controller.dart';
// import '../controller/personal_info_controller.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final controller = Get.put(PersonalInfoController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SafeArea(
      top: false,
      child: Obx(() {
        return controller.isLoading.isTrue
            ? customLoader(AppColors.PRIMARY_COLOR)
            : Column(
                children: [
                  PrimaryAppBarr(
                    isPrefix: true,
                    prefixColor: AppColors.BLACK,
                    centerText: "personalInformation".tr,
                    middleFontSize: AppDimensions.FONT_SIZE_20,
                    middlefontColor: AppColors.WHITE_COLOR,
                    appBarColor: AppColors.PRIMARY_COLOR,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: AppPaddings.defaultPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            vSizedBox(),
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
                                                File(controller
                                                    .profileImage.value),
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
                                                      LoggedInUserData.instance
                                                          .userData!.image!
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
                                            var image = await controller
                                                .pickImage(false);
                                            if (image != '') {
                                              controller.profileImage.value =
                                                  image;
                                            }
                                            Get.back();
                                          },
                                          onCameraTap: () async {
                                            var image = await controller
                                                .pickImage(true);
                                            if (image != '') {
                                              controller.profileImage.value =
                                                  image;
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
                                          backgroundColor:
                                              AppColors.PRIMARY_COLOR,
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
                            vSizedBox(height: Get.height * 0.04),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppText(
                                        text: 'firstName'.tr,
                                        fontWeight: FontWeight.w500,
                                        size: AppDimensions.FONT_SIZE_18,
                                      ),
                                      SizedBox(height: Get.height * 0.01),
                                      AppTextField(
                                        hint: LoggedInUserData
                                                .instance.userData?.firstName ??
                                            '',
                                        controller:
                                            controller.firsNameController,
                                        borderRadius:
                                            AppBorderRadius.BORDER_RADIUS_05,
                                      )
                                    ],
                                  ),
                                ),
                                SizedBox(width: Get.width * 0.02),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppText(
                                        text: 'lastName'.tr,
                                        fontWeight: FontWeight.w500,
                                        size: AppDimensions.FONT_SIZE_18,
                                      ),
                                      SizedBox(height: Get.height * 0.01),
                                      AppTextField(
                                        hint: LoggedInUserData
                                                .instance.userData?.lastName ??
                                            '',
                                        controller:
                                            controller.lastNameController,
                                        borderRadius:
                                            AppBorderRadius.BORDER_RADIUS_05,
                                      )
                                    ],
                                  ),
                                )
                              ],
                            ),
                            vSizedBox(),
                            AppText(
                              text: 'email'.tr,
                              fontWeight: FontWeight.w500,
                              size: AppDimensions.FONT_SIZE_18,
                            ),
                            SizedBox(height: Get.height * 0.01),
                            AppTextField(
                              hint: LoggedInUserData.instance.userData?.email ??
                                  '',
                              controller: controller.emailController,
                              borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                              isEnabled: false,
                            ),
                            vSizedBox(),
                            AppText(
                              text: 'phoneNumber'.tr,
                              fontWeight: FontWeight.w500,
                              size: AppDimensions.FONT_SIZE_18,
                            ),
                            SizedBox(height: Get.height * 0.01),
                            Localizations.override(
                              context: context,
                              locale: const Locale('en', 'US'),
                              child: AppTextField(
                                hint:
                                    LoggedInUserData.instance.userData?.phone ??
                                        '',
                                controller: controller.phoneController,
                                borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                                isEnabled: false,
                              ),
                            ),
                            vSizedBox(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: AppPaddings.defaultPadding,
                    child: AppButton(
                      buttonWidth: Get.width,
                      buttonRadius: BorderRadius.circular(100),
                      buttonName: 'Update'.tr,
                      buttonColor: AppColors.PRIMARY_COLOR,
                      textColor: AppColors.WHITE_COLOR,
                      onTap: () {
                        controller.updateUserProfile();
                      },
                    ),
                  ),
                ],
              );
      }),
    ));
  }
}
