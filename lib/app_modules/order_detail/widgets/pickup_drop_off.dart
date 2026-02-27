import 'package:flutter_dash/flutter_dash.dart';
import 'package:get/get.dart';
// import 'package:truck_dropp/app_modules/dashboard/view/order_screen/Model/order_detail_model.dart';
import 'package:truck_dropp/app_modules/order_detail/model/order_detail_model.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

pickupDropOffWidget({
  bool isName = false,
  String pickUpAddress = 'Schenectady, United States  United States ',
  String dropOffAddress = 'Schenectady, United States  United States ',
  String senderNme = 'Sender name',
  String receiverName = "Receiver name",
  String status = "",
  required String orderType,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Column(
          children: [
            SvgPicture.asset(AppImages.pinSvg),
            Dash(
              direction: Axis.vertical,
              length: isName ? 65 : 42,
              dashLength: 04,
              dashColor: AppColors.PRIMARY_COLOR,
            ),
            SvgPicture.asset(AppImages.pinSvg),
          ],
        ),
      ),
      hSizedBox(width: 10),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                      text: "order_from".tr,
                      fontWeight: FontWeight.w600,
                      size: AppDimensions.FONT_SIZE_16),
                  isName
                      ? AppText(
                          text: senderNme,
                          fontWeight: FontWeight.w400,
                          size: AppDimensions.FONT_SIZE_16)
                      : const SizedBox.shrink(),
                  SizedBox(
                    width: Get.width * 0.74,
                    child: AppText(
                        maxLines: 1,
                        text: pickUpAddress,
                        size: AppDimensions.FONT_SIZE_14),
                  ),
                ],
              )
            ],
          ),
          vSizedBox(),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  orderType == 'pickup'
                      ? AppText(text: 'Pickup to')
                      : AppText(
                          text: status == 'completed'
                              ? "delivered_to".tr
                              : 'deliver_to'.tr,
                          fontWeight: FontWeight.w600,
                          size: AppDimensions.FONT_SIZE_16),
                  isName
                      ? AppText(
                          text: receiverName,
                          fontWeight: FontWeight.w400,
                          size: AppDimensions.FONT_SIZE_16)
                      : const SizedBox.shrink(),
                  SizedBox(
                    width: Get.width * 0.74,
                    child: AppText(
                        maxLines: 1,
                        text: dropOffAddress,
                        size: AppDimensions.FONT_SIZE_14),
                  ),
                ],
              )
            ],
          ),
        ],
      )
    ],
  );
}

deliveryStatusWidget({OrderDetail? orderData}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      stepWidget(
          color: AppColors.PRIMARY_COLOR,
          title: 'on_the_way_pickup'.tr,
          detail: '${'arrive_at_pickup'.tr} 2 minutes',
          date: '02:20 pm'),
      stepWidget(
          color: AppColors.GRAY,
          title: 'On the way to Pickup',
          detail: '',
          date: '02:20 pm'),
      stepWidget(
          color: AppColors.GRAY,
          title: 'On the way to Pickup',
          detail: '',
          date: '02:20 pm'),
      stepWidget(
          color: AppColors.GRAY,
          title: 'On the way to Pickup',
          detail: '',
          date: '02:20 pm',
          isLine: false),
    ],
  );
}

Widget stepWidget(
    {Color? color,
    bool isLine = true,
    String title = '',
    String detail = '',
    String date = ''}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color!.withOpacity(.3),
                  border: Border.all(color: AppColors.PRIMARY_COLOR)),
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: CircleAvatar(
                  radius: 6,
                  backgroundColor: color,
                ),
              ),
            ),
            isLine
                ? Container(
                    height: Get.height * 0.06,
                    width: 1,
                    color: color,
                  )
                : const SizedBox.shrink(),
          ],
        ),
      ),
      hSizedBox(),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
              text: title,
              fontWeight: FontWeight.w600,
              color: color,
              size: AppDimensions.FONT_SIZE_16),
          SizedBox(
            width: Get.width * 0.6,
            child: AppText(
                color: AppColors.GRAY,
                maxLines: 2,
                text: detail,
                size: AppDimensions.FONT_SIZE_14),
          ),
        ],
      ),
      const Spacer(),
      AppText(maxLines: 1, text: date, size: AppDimensions.FONT_SIZE_14),
    ],
  );
}
