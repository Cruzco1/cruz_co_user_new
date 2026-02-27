import 'package:get/get.dart';
// import 'package:truck_dropp/app_modules/dashboard/view/order_screen/Model/order_detail_model.dart';
import 'package:truck_dropp/app_modules/order_detail/model/order_detail_model.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

import '../../../../../../../utils/constants/app_constants.dart';

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// import '../../../../../../food_delivery_module/view/product_detail/Model/procut_details_model.dart';

class OrrderSummary extends StatefulWidget {
  final OrderDetail orderData;

  const OrrderSummary({Key? key, required this.orderData}) : super(key: key);

  @override
  State<OrrderSummary> createState() => _OrrderSummaryState();
}

class _OrrderSummaryState extends State<OrrderSummary> {
  late int remainingMinutes;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    remainingMinutes =
        int.tryParse(widget.orderData.deliveredAt.toString()) ?? 0;

    if (widget.orderData.status == 'picked_up' ||
        widget.orderData.status == 'onTheWay') {
      startCountdown();
    }
  }

  void startCountdown() {
    timer = Timer.periodic(Duration(minutes: 1), (timer) {
      if (!mounted) return;
      if (remainingMinutes > 0) {
        setState(() {
          remainingMinutes--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String formatDurationText(int minutes) {
    if (minutes >= 60) {
      final hours = (minutes / 60).floor();
      final remainingMinutes = minutes % 60;

      if (remainingMinutes == 0) {
        return '$hours ${'hours'.tr}';
      } else {
        return '$hours ${'hours'.tr} $remainingMinutes ${'minutes'.tr}';
      }
    } else {
      return '$minutes ${'minutes'.tr}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderData = widget.orderData;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        vSizedBox(height: Get.height * 0.01),

        Column(
          children: [
            Row(
              children: [
                AppText(
                  text: 'deliveryStatus'.tr,
                  size: AppDimensions.FONT_SIZE_20,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
            vSizedBox(height: Get.height * 0.02),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                stepWidget(
                    color: orderData.status == 'accepted' ||
                            orderData.status == 'picked_up' ||
                            orderData.status == 'completed'
                        ? AppColors.PRIMARY_COLOR
                        : AppColors.GRAY,
                    title: 'accepted'.tr,
                    detail: 'yourOrderIsAccepted'.tr,
                    date: ''),
                stepWidget(
                    color: orderData.status == 'picked_up' ||
                            orderData.status == 'completed'
                        ? AppColors.PRIMARY_COLOR
                        : AppColors.GRAY,
                    title: 'OnTheWay'.tr,
                    detail: 'yourOrderIsOnTheWay'.tr,
                    date: ''),
                stepWidget(
                    color: orderData.status == 'completed'
                        ? AppColors.PRIMARY_COLOR
                        : AppColors.GRAY,
                    title: 'completed'.tr,
                    detail: 'yourOrderIsArrived'.tr,
                    date: '',
                    isLine: false),
              ],
            ),
          ],
        ),
        vSizedBox(height: Get.height * 0.01),
        AppText(
          text: 'order_summery'.tr,
          size: AppDimensions.FONT_SIZE_20,
          fontWeight: FontWeight.w600,
        ),
        vSizedBox(height: Get.height * 0.01),
        // orderSummary(
        //     title: 'SubTotal'.tr,
        //     price: double.parse(orderData.subTotal).toStringAsFixed(2)),
        // orderSummary(
        //     title: 'delivery_fee'.tr,
        //     price: double.parse(orderData.deliveryCharges.toString())
        //         .toStringAsFixed(2)),
        // orderSummary(
        //     title: 'Tip'.tr,
        //     price: double.parse(orderData.driverTip.toString())
        //         .toStringAsFixed(2)),
        // orderSummary(
        //     title: 'service_fee'.tr,
        //     price: double.parse(orderData.serviceFee.toString())
        //         .toStringAsFixed(2)),
        Divider(color: AppColors.LIGHT_GREY_COLOR),
        orderSummary(
          title: 'Total'.tr,
          price: double.parse(orderData.total.toString()).toStringAsFixed(2),
          weight: FontWeight.w700,
          fontSize: AppDimensions.FONT_SIZE_18,
        ),
      ],
    );
  }
}

String formatDurationText(int minutes) {
  if (minutes >= 60) {
    final hours = (minutes / 60).floor();
    final remainingMinutes = minutes % 60;

    if (remainingMinutes == 0) {
      return '$hours ${'hours'.tr}';
    } else {
      return '$hours ${'hours'.tr} $remainingMinutes ${'minutes'.tr}';
    }
  } else {
    return '$minutes ${'minutes'.tr}';
  }
}

itemRow(
    {required Product product,
    String itemsCount = '',
    String itemName = '',
    String itemPrice = ''}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        AppText(text: 'x$itemsCount', size: AppDimensions.FONT_SIZE_16),
        hSizedBox(width: Get.width * 0.02),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: SizedBox(
            width: Get.width * 0.52,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                    text: itemName.capitalizeFirst!,
                    size: AppDimensions.FONT_SIZE_16),
                getAddonNames(product.addons) == null
                    ? SizedBox.shrink()
                    : AppText(
                        text: getAddonNames(product.addons)!.capitalizeFirst!,
                        size: AppDimensions.FONT_SIZE_10),
              ],
            ),
          ),
        ),
        const Spacer(),
        AppText(
            text:
                '${Setup.currencySymbol}${getTotalAddonPrice(product.addons) != null ? double.parse(itemPrice) + (double.parse(itemsCount) * double.parse(getTotalAddonPrice(product.addons).toString())) : itemPrice}',
            size: AppDimensions.FONT_SIZE_14,
            fontWeight: FontWeight.w600),
      ],
    ),
  );
}

orderSummary({
  String title = '',
  String price = '',
  FontWeight weight = FontWeight.w500,
  double fontSize = AppDimensions.FONT_SIZE_16,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          text: title,
          size: fontSize,
          fontWeight: weight,
        ),
        AppText(
          text: '${Setup.currencySymbol}${price}',
          size: fontSize,
          fontWeight: weight,
        ),
      ],
    ),
  );
}

String? getAddonNames(List<Addons>? addons) {
  if (addons == null || addons.isEmpty) return null;
  return addons.map((e) => e.name).join(', ');
}

double? getTotalAddonPrice(List<Addons>? addons) {
  if (addons == null || addons.isEmpty) return null;

  return addons.fold(0.0, (sum, e) {
    //  final price = e.price;
    return sum! + (double.tryParse('') ?? 0.0);
  });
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
