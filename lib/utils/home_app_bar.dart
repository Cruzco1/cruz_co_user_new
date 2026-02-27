import 'dart:io';

// import 'package:dropper/utils/app_imports/app_imports.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_imports/app_imports.dart';

// import '../app_imports/app_imports.dart';

// ignore: must_be_immutable
class PrimaryAppBarHome extends StatelessWidget {
  bool isPrefix;
  bool isHelp;
  bool isImage;
  Widget suffix;
  String title;
  String location;
  Widget? suffixWidget;
  bool isAddress;
  bool isDivider;
  Color? appBarColor;
  Color imageColor;
  Color prefixColor;
  Color titleFontColor;
  double titleFontSize;
  FontWeight titleFontWeight;
  VoidCallback? onLocationButtonTap;
  VoidCallback? onHelpTap;
  PrimaryAppBarHome({
    super.key,
    this.isPrefix = true,
    this.isHelp = false,
    this.isImage = true,
    this.suffix = const SizedBox(),
    this.title = 'Cruz',
    this.location = '1123 Black Avenue, jackson Street',
    this.isDivider = true,
    this.suffixWidget,
    this.isAddress = false,
    this.appBarColor,
    this.imageColor = Colors.white,
    this.titleFontSize = AppDimensions.FONT_SIZE_20,
    this.titleFontWeight = FontWeight.w600,
    this.titleFontColor = Colors.white,
    this.prefixColor = Colors.white,
    this.onLocationButtonTap,
    this.onHelpTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: appBarColor ?? AppColors.PRIMARY_COLOR,
        //     boxShadow: [
        //   BoxShadow(
        //       color: isImage
        //           ? isDivider
        //               ? AppColors.LIGHT_GREY_COLOR.withOpacity(.5)
        //               : AppColors.TRANSPARENT_COLOR
        //           : AppColors.TRANSPARENT_COLOR,
        //       spreadRadius: 5,
        //       blurRadius: 5)
        // ],
      ),
      // color: appBarColor,
      child: Padding(
        padding: EdgeInsets.only(
            top: GetPlatform.isIOS ? 70.0 : 50,
            left: 16,
            right: 16,
            bottom: 10),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                isPrefix == true
                    ? InkWell(
                        onTap: () {
                          Get.back();
                        },
                        child: Icon(
                          Icons.arrow_back,
                          color: prefixColor,
                        ),
                      )
                    : const SizedBox(
                        width: 24,
                      ),
                isImage
                    ? Row(
                        children: [
                          Image.asset(
                            'assets/images/CruzCo_Logo.png',
                            //  AppImages.ethnoCartLogoWithOutName,
                            // color: imageColor,
                            height: 30,
                          ),
                          // SizedBox(width: 5),
                          // AppText(
                          //   text: "Enthnocart",
                          //   color: AppColors.PRIMARY_COLOR,
                          //   fontWeight: FontWeight.w600,
                          // )
                        ],
                      )
                    : SizedBox(
                        // height: 30,
                        child: AppText(
                            text: title,
                            fontWeight: titleFontWeight,
                            size: titleFontSize,
                            color: titleFontColor),
                      ),
                isHelp
                    ? GestureDetector(
                        onTap: () async {
                          var phoneNumber = '+201100804109';
                          var whatsappUrl =
                              "https://wa.me/$phoneNumber/?text=LunchBox help";
                          if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
                            launchUrl(Uri.parse(whatsappUrl));
                          } else {
                            if (Platform.isAndroid) {
                              // Open the Play Store on Android
                              var storeUrl =
                                  'https://play.google.com/store/apps/details?id=com.whatsapp';
                              if (await canLaunchUrl(Uri.parse(storeUrl))) {
                                launchUrl(Uri.parse(storeUrl));
                              } else {
                                appToastView(
                                    title:
                                        "WhatsApp is not installed on your device");
                              }
                            } else if (Platform.isIOS) {
                              // Open the App Store on iOS
                              var storeUrl =
                                  'https://apps.apple.com/us/app/whatsapp-messenger/id310633997';
                              if (await canLaunchUrl(Uri.parse(storeUrl))) {
                                launchUrl(Uri.parse(storeUrl));
                              } else {
                                appToastView(
                                    title:
                                        "WhatsApp is not installed on your device");
                              }
                            } else {
                              appToastView(
                                  title:
                                      "WhatsApp is not installed on your device");
                            }
                          }
                        },
                        child: AppText(
                            text: 'Help'.tr,
                            color: prefixColor,
                            size: AppDimensions.FONT_SIZE_16),
                      )
                    : SizedBox(
                        width: Get.width * 0.09,
                      )
              ],
            ),
            SizedBox(
              height: Get.height * 0.01,
            ),
            Divider(
              color: AppColors.GRAY.withAlpha(50),
            )
          ],
        ),
      ),
    );
  }
}
