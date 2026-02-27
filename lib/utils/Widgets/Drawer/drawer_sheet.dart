// ignore_for_file: prefer_const_constructors, sized_box_for_whitespace, unused_element, deprecated_member_use

import 'package:get/get.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
import 'package:url_launcher/url_launcher.dart';

void _launchUrl(String url) async {
  if (url.contains("https://www")) {
    await launch(url);
  } else {
    throw "Could not launch $url";
  }
}

Widget sheetRow(BuildContext context, icon, String lable, {Color? textColor}) {
  return lable == ''
      ? SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: [
              SvgPicture.asset(
                icon,
                height: MediaQuery.of(context).size.height * .03,
                color: AppColors.BLACK,
              ),
              SizedBox(
                width: Get.width * .05,
              ),
              AppText(
                text: lable,
                size: AppDimensions.FONT_SIZE_16,
                fontWeight: FontWeights.bold,
                color: textColor ?? AppColors.BLACK,
              ),
              Spacer(
                flex: 15,
              ),
            ],
          ),
        );
}

// List drawerOptions = storageBox.read(StorageConstants.loggedInData) == null
//     ? []
//     : [
//         {
//           'icon': AppImages.personalInfo,
//           'name': "Edit Profile",
//           'onTap': () {
//             Get.toNamed(Routes.personalInfo);
//           }
//         },
//         {'icon': AppImages.cards, 'name': 'Payment Method', 'onTap': () {}},
//         {
//           'icon': AppImages.orderSvg,
//           'name': 'My Orders',
//           'onTap': () {
//             Get.to(OrdersScreen());
//           }
//         },
//         {
//           'icon': AppImages.address,
//           'name': 'My Addresses',
//           'onTap': () {
//             Get.toNamed(Routes.addressScreen);
//           }
//         },
//         {
//           'icon': AppImages.help,
//           'name': 'Help',
//           'onTap': () {
//             launchUrl(Uri.parse('https://www.google.com'));
//           }
//         },
//         {
//           'icon': AppImages.rate,
//           'name': 'Rate the App',
//           'onTap': () {
//             launchUrl(Uri.parse('https://play.google.com/store/apps'));
//           }
//         },
//         {
//           'icon': AppImages.logOut,
//           'name': 'Log Out',
//           'onTap': () {
//             Get.bottomSheet(warningBottomSheet(
//                 title: 'Are you sure you want to logout?',
//                 isDescription: false,
//                 confirmTap: () async {
//                   await storageBox.remove(StorageConstants.loggedInData);
//                   Get.offAllNamed(Routes.mainAuthScreen);
//                 },
//                 cancelTap: () {
//                   Get.back();
//                 }));
//           }
//         },
//       ];
