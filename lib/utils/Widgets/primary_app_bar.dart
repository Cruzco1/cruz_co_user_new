import 'package:get/get.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

// import '../../app_modules/dashboard/view/home_sceen/view/widgets/address_bottom_sheet.dart';
import '../../data/data_sources/logged_in_user_data.dart';

class PrimaryAppBarr extends StatelessWidget {
  bool isPrefix;
  bool isSuffix;
  bool isImage;
  Widget suffix;
  String centerText;
  String location;
  bool isSurffix;
  Widget? surffixWidget;
  bool isAddress;
  bool isDivider;
  bool isClickIcon;
  Color appBarColor;
  Color? imageColor;
  Color prefixColor;
  Color middlefontColor;
  double middleFontSize;
  FontWeight middleFontWeight;
  VoidCallback? onLocationButtonTap;
  VoidCallback? prefixTap;
  bool isCart;
  PrimaryAppBarr({
    super.key,
    this.isPrefix = false,
    this.isCart = false,
    this.isSuffix = false,
    this.isImage = false,
    this.isClickIcon = false,
    this.suffix = const SizedBox(),
    this.centerText = 'EthnoCart',
    this.location = '1123 Black Avenue, jackson Street',
    this.isSurffix = false,
    this.isDivider = true,
    this.surffixWidget,
    this.isAddress = false,
    this.appBarColor = Colors.white,
    this.imageColor,
    this.middleFontSize = AppDimensions.FONT_SIZE_14,
    this.middleFontWeight = FontWeight.w500,
    this.middlefontColor = Colors.black,
    this.prefixColor = Colors.black,
    this.onLocationButtonTap,
    this.prefixTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: appBarColor, boxShadow: [
        BoxShadow(
            color: isImage
                ? isDivider
                    ? AppColors.LIGHT_GREY_COLOR.withOpacity(.5)
                    : AppColors.TRANSPARENT_COLOR
                : AppColors.TRANSPARENT_COLOR,
            spreadRadius: 5,
            blurRadius: 5)
      ]),
      // color: appBarColor,
      child: Padding(
        padding: EdgeInsets.only(
            top: GetPlatform.isIOS ? 70.0 : 30,
            left: 16,
            right: 16,
            bottom: GetPlatform.isIOS ? 10 : 05),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                isPrefix == true
                    ? InkWell(
                        onTap: prefixTap ??
                            () {
                              Get.back();
                            },
                        child: CircleAvatar(
                          backgroundColor: AppColors.WHITE_COLOR,
                          child: Container(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(
                              Icons.arrow_back_ios,
                              size: Get.width * .05,
                              color: prefixColor,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
                isImage
                    ? Image.asset(
                        AppImages.logoPngAppbar,
                        color: imageColor,
                        height: Get.height * .08,
                      )
                    : Column(
                        children: [
                          AppText(
                              text: centerText,
                              fontWeight: middleFontWeight,
                              size: AppDimensions.FONT_SIZE_22,
                              color: middlefontColor),
                          isCart
                              ? Localizations.override(
                                  context: context,
                                  locale: const Locale('en', 'US'),
                                  child: InkWell(
                                    onTap: () {
                                      // Get.bottomSheet(
                                      //         const AddressBottomSheet(),
                                      //         isScrollControlled: true)
                                      //     .whenComplete(() {
                                      //   //  controller.firstLoadHomeData();
                                      // });
                                    },
                                    child: SizedBox(
                                      width: Get.width * .75,
                                      child: AppText(
                                          text: LoggedInUserData
                                                  .instance.address ??
                                              "",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          size: AppDimensions.FONT_SIZE_12),
                                    ),
                                  ),
                                )
                              : SizedBox.shrink(),
                        ],
                      ),
                // isSurffix == true ? surffixWidget! : const SizedBox.shrink(),
                isSuffix
                    ? suffix
                    : SizedBox(
                        width: Get.width * 0.05,
                      )
              ],
            ),
            isAddress ? vSizedBox() : const SizedBox.shrink(),
            isAddress
                ? InkWell(
                    onTap: onLocationButtonTap,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppText(
                          text: 'deliverTo'.tr,
                          fontWeight: FontWeight.w500,
                          size: AppDimensions.FONT_SIZE_14,
                        ),
                        SizedBox(
                            width: Get.width * 0.4,
                            child: AppText(
                              text: LoggedInUserData.instance.address ??
                                  'Loading...',
                              overflow: TextOverflow.ellipsis,
                              fontWeight: FontWeights.medium,
                              color: AppColors.PRIMARY_COLOR,
                              size: AppDimensions.FONT_SIZE_14,
                            )),
                        isClickIcon
                            ? InkWell(
                                onTap: onLocationButtonTap,
                                child: CircleAvatar(
                                  backgroundColor: AppColors.PRIMARY_COLOR,
                                  radius: 08,
                                  child: SvgPicture.asset(
                                    AppImages.dropdownSvg,
                                    height: 05,
                                    width: 05,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink()
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
            /* isDivider
                ? Divider(color: AppColors.LIGHT_GREY_COLOR)
                :*/
            SizedBox(
              height: Get.height * 0.01,
            ),
          ],
        ),
      ),
    );
  }
}
