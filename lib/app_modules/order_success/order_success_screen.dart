import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart'; // Add lottie package
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
import 'package:truck_dropp/app_modules/order_detail/order_detail_screen.dart';

import '../bottom_navigation_bar/bottom_navigation_bar.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments ?? {};

    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
            onTap: () {
              Get.offAll(CustomBottomNavBar());
            },
            child: Icon(Icons.arrow_back)),
      ),
      // backgroundColor: AppColors.b, // Use your app background color
      body: WillPopScope(
        onWillPop: () async => false,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: AppPaddings.horizontal.copyWith(top: 40, bottom: 24),
              child: Column(
                //  PrimaryApp

                // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(height: Get.height * 0.2),

                  /// Animated Success
                  Column(
                    children: [
                      Lottie.asset(
                        'assets/check_done.json',
                        height: 160,
                        width: 160,
                        repeat: true,
                      ),
                      vSizedBox(height: 20),
                      AppText(
                        text: 'orderedSuccessfully'.tr,
                        size: 26,
                        fontWeight: FontWeight.bold,
                        textAlign: TextAlign.center,
                      ),
                      vSizedBox(height: 8),
                      AppText(
                        text:
                            '${'order_number'.tr}: ${args['orderNumber'] ?? ''}',
                        size: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.GRAY,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),

                  /// View Order Button
                  AppButton(
                    buttonWidth: Get.width,
                    buttonName: 'view_order'.tr,
                    buttonRadius: AppBorderRadius.BORDER_RADIUS_30,
                    buttonColor: AppColors.PRIMARY_COLOR,
                    textColor: Colors.white,
                    onTap: () {
                      debugPrint(
                          '........................orderNumber..${args['orderNumber']}');
                      Get.to(OrderDetailScreen(), arguments: {
                        'orderNumber': args['orderNumber'] ?? '',
                      });
                      // Get.offNamed(Routes.orderDetailScreen, arguments: {
                      //   'restId': args['restId'] ?? '',
                      //   'orderNumber': args['orderNumber'] ?? '',
                      //   'fromSuccess': true,
                      // });
                    },
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
