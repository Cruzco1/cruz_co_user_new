import 'package:get/get.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

Widget warningBottomSheet(
    {String title = '',
    String des = '',
    VoidCallback? cancelTap,
    VoidCallback? confirmTap,
    bool isDescription = false}) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: AppBorderRadius.BORDER_RADIUS_12,
      color: AppColors.WHITE_COLOR,
    ),
    child: Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.center,
            child: Container(
              height: 3,
              width: 50,
              decoration: BoxDecoration(
                  color: AppColors.PRIMARY_COLOR,
                  borderRadius: AppBorderRadius.BORDER_RADIUS_05),
            ),
          ),
          vSizedBox(),
          AppText(
              text: title,
              fontWeight: FontWeight.w600,
              size: AppDimensions.FONT_SIZE_20,
              textAlign: TextAlign.center),
          isDescription
              ? AppText(
                  text: des,
                  fontWeight: FontWeight.w400,
                  size: AppDimensions.FONT_SIZE_16,
                  // textAlign: TextAlign.center
                )
              : const SizedBox.shrink(),
          vSizedBox(),
          Row(
            children: [
              Expanded(
                  child: AppButton(
                      buttonName: 'yes'.tr,
                      buttonColor: AppColors.WHITE_COLOR,
                      buttonRadius: AppBorderRadius.BORDER_RADIUS_100,
                      borderColor: AppColors.LIGHT_GREY_COLOR,
                      textColor: AppColors.BLACK,
                      onTap: confirmTap!)),
              hSizedBox(),
              Expanded(
                  child: AppButton(
                      buttonRadius: AppBorderRadius.BORDER_RADIUS_100,
                      buttonName: 'cancel'.tr,
                      buttonColor: AppColors.PRIMARY_COLOR,
                      textColor: AppColors.WHITE_COLOR,
                      onTap: cancelTap!)),
            ],
          ),
          vSizedBox(height: Get.height * 0.05)
        ],
      ),
    ),
  );
}
