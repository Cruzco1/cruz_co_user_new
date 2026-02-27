import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:truck_dropp/app_modules/notification/notification_screen.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

import '../../utils/Widgets/warning_bottomsheet.dart';
import 'controller/profle_controller.dart';

class SettingScreen extends StatelessWidget {
  SettingScreen({super.key});
  final controller = Get.put(PersonalInfoController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.WHITE_COLOR,
        title: AppText(
            text: 'Settings'.tr,
            size: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.BLACK),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            SizedBox(
              height: 40,
            ),
            _buildMenuItem(
              icon: Icons.logout,
              title: "Delete Account",
              onTap: () {
                Get.bottomSheet(warningBottomSheet(
                    title: 'sure_to_delete'.tr,
                    isDescription: false,
                    confirmTap: () async {
                      controller.deleteUserAccount();
                      // await storageBox
                      //     .remove(StorageConstants.loggedInData);
                      // LoggedInUserData.instance.userData = null;
                      // await FirebaseAuth.instance.signOut();
                      // Get.offAllNamed(Routes.mainAuthScreen);
                    },
                    cancelTap: () {
                      Get.back();
                    }));
                // Handle sign out
              },
              showArrow: false,
              //  isSignOut: true,
            ),
            _buildMenuItem(
              icon: Icons.notification_important_rounded,
              title: "Notifications",
              onTap: () {
                Get.to(NotificationScreen());
                // Get.bottomSheet(warningBottomSheet(
                //     title: 'Notification'.tr,
                //     isDescription: false,
                //     confirmTap: () async {
                //       Get,
                //      // controller.deleteUserAccount();
                //       // await storageBox
                //       //     .remove(StorageConstants.loggedInData);
                //       // LoggedInUserData.instance.userData = null;
                //       // await FirebaseAuth.instance.signOut();
                //       // Get.offAllNamed(Routes.mainAuthScreen);
                //     },
                //     cancelTap: () {
                //       Get.back();
                //     }));
                // Handle sign out
              },
              showArrow: false,
              //  isSignOut: true,
            ),
          ],
        ),
      ),
    );
  }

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
