import 'package:get/get.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/app_modules/order_detail/order_detail_screen.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

import '../../../utils/constants/app_constants.dart';
import '../controller/order_list_controller.dart';
import '../model/food_order_list.dart';

class FoodOrdersScreen extends StatelessWidget {
  FoodOrdersScreen(
      {Key? key,
      required this.foodOrders,
      required this.controller,
      required this.orderListController,
      required this.foodOrdersCompleted})
      : super(key: key);

  var foodOrders = <NewOrder>[];
  var foodOrdersCompleted = <NewOrder>[];
  ScrollController controller;
  OrderListController orderListController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        controller: orderListController.scrollController,
        child: Column(
          children: [
            foodOrders.isEmpty
                ? const SizedBox.shrink()
                : Row(
                    children: [
                      // Padding(
                      //   padding: AppPaddings.defaultPadding,
                      //   child: AppText(
                      //       text: "new_order".tr,
                      //       size: AppDimensions.FONT_SIZE_18,
                      //       fontWeight: FontWeight.w700),
                      // ),
                    ],
                  ),
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: foodOrders.length,
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                return Padding(
                  padding: AppPaddings.horizontal,
                  child: InkWell(
                      onTap: () async {
                        Get.to(OrderDetailScreen(), arguments: {
                          'orderNumber': foodOrders[index].id.toString()
                        });
                        // await Get.toNamed(Routes.orderDetailScreen, arguments: {
                        //   //  'restId': foodOrders[index].restaurantId.toString(),
                        //   'orderNumber': foodOrders[index].id.toString()
                        // });
                        //    orderListController.firstLoadOrderList(loading: false);
                      },
                      child: FoodCardWidget(
                        orderData: foodOrders[index],
                        index: index,
                      )),
                );
              },
            ),
            foodOrdersCompleted.isEmpty
                ? const SizedBox.shrink()
                : Row(
                    children: [
                      Padding(
                        padding: AppPaddings.defaultPadding,
                        child: AppText(
                            text: "order_history".tr,
                            size: AppDimensions.FONT_SIZE_18,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: foodOrdersCompleted.length,
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                return Padding(
                  padding: AppPaddings.horizontal,
                  child: InkWell(
                      onTap: () {
                        //    Get.to(Order)
                        // Get.toNamed(Routes.orderDetailScreen, arguments: {
                        //   // 'restId': foodOrdersCompleted[index]
                        //   //     .restaurantId
                        //   //     .toString(),
                        //   'orderNumber':
                        //       foodOrdersCompleted[index].id.toString()
                        // });
                      },
                      child: FoodCardWidget(
                          index: index, orderData: foodOrdersCompleted[index])),
                );
              },
            ),
            orderListController.isLoadMoreRunning.isTrue
                ? customLoader(AppColors.PRIMARY_COLOR)
                : const SizedBox.shrink(),
            orderListController.isLoadMoreRunning.isTrue
                ? vSizedBox(height: Get.height * .1)
                : const SizedBox.shrink()
          ],
        ),
      ),
    );
  }
}

class FoodCardWidget extends StatelessWidget {
  final NewOrder orderData;
  final int index;
  const FoodCardWidget({Key? key, required this.orderData, required this.index})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Container(
        padding: AppPaddings.defaultPadding,
        width: Get.width,
        decoration: BoxDecoration(
            color: AppColors.WHITE_COLOR,
            borderRadius: AppBorderRadius.BORDER_RADIUS_10,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 5,
                blurRadius: 7,
                offset: const Offset(0, 1),
              ),
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppText(
                    text: HelperFunctions()
                        .getDateWithMonthName(date: orderData.createdAt),
                    size: AppDimensions.FONT_SIZE_14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Icon(
                    Icons.circle,
                    color: AppColors.PRIMARY_COLOR,
                    size: 8,
                  ),
                ),
                AppText(
                    text: HelperFunctions()
                        .getTimeWithAmPm(date: orderData.createdAt),
                    size: AppDimensions.FONT_SIZE_14),
                Spacer(),
                AppText(
                  text: '${'order_number'.tr} ${orderData.id.toString()}',
                  size: AppDimensions.FONT_SIZE_14,
                ),
              ],
            ),
            vSizedBox(height: Get.height * 0.01),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      if (orderData.vehicle?.logo != null)
                        AppCacheImageView(
                          imageUrl: ApiConstant.imageBaseUrl +
                              orderData.vehicle!.logo,
                          width: 100,
                          height: 100,
                        ),

                      SizedBox(
                          width:
                              12), // This is a fixed size instead of Get.width * 0.02
                      AppText(
                          text: orderData.vehicle?.name ?? '',
                          fontWeight: FontWeight.w600,
                          size: 18)
                    ],
                  ),
                ),
                AppText(
                  text:
                      "${Setup.currencySymbol}${double.parse(orderData.total.toString()).toStringAsFixed(2)}",
                  size: AppDimensions.FONT_SIZE_12,
                  fontWeight: FontWeight.w800,
                ),
              ],
            ),
            vSizedBox(height: Get.height * 0.01),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText(
                    text: "${"orderProcessed".tr}: ${orderData.status.tr}",
                    size: AppDimensions.FONT_SIZE_14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.PRIMARY_COLOR),
                InkWell(
                  onTap: () {
                    Get.toNamed(Routes.orderDetailScreen, arguments: {
                      //'restId': orderData.restaurantId.toString(),
                      'orderNumber': orderData.id.toString()
                    });
                  },
                  child: AppText(
                      text: "track_order".tr,
                      size: AppDimensions.FONT_SIZE_14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.PRIMARY_COLOR,
                      underLine: TextDecoration.underline),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
