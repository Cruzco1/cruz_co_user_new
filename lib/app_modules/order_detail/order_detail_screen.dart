import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/app_modules/auth/login/Model/auth_api_response.dart';
import 'package:truck_dropp/app_modules/bottom_navigation_bar/bottom_navigation_bar.dart';
import 'package:truck_dropp/app_modules/order_detail/controller/order_detail_controller.dart';
import 'package:truck_dropp/app_modules/order_detail/widgets/order_summary.dart';
import 'package:truck_dropp/app_modules/order_detail/widgets/pickup_drop_off.dart';
// import 'package:truck_dropp/app_modules/dashboard/view/order_screen/Controller/order_details_controller.dart';
// import 'package:truck_dropp/app_modules/dashboard/view/order_screen/Model/order_detail_model.dart';
import 'package:truck_dropp/data/data_sources/logged_in_user_data.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

import '../../utils/Widgets/primary_app_bar.dart';
import 'model/order_detail_model.dart';

// import '../../../../../../ChatModule/Chat/Screen/ChatScreen.dart';
// import '../../../../../../auth/login/Model/auth_api_response.dart';
// import '../../../../../../bottom_bar/bottom_bar.dart';
// import '../../../../../../help/view/help_view.dart';
// import '../widgets/order_summary.dart';

class OrderDetailScreen extends StatefulWidget {
  OrderDetailScreen({super.key});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  var controller = Get.put(OrderDetailsController());

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initializeData(context);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: WillPopScope(
          onWillPop: () async {
            if (Get.arguments['fromSuccess'] == false ||
                Get.arguments['fromSuccess'] == null) {
              Get.back();
              return false;
            } else {
              //   Get.to(MainBottomNavScreen());

              //   Get.offAllNamed(Routes.foodDeliveryMain, arguments: false);
              if (storageBox.read(StorageConstants.loggedInData) == null) {
              } else {
                var data = storageBox.read(StorageConstants.loggedInData);
                var authData = AuthApiResponse.fromJson(jsonDecode(data));
                LoggedInUserData.instance.userData = authData.data!;
                // LoggedInUserData.instance.productBaseUrl =
                //     authData.data!.baseUrl;
              }
              return false;
            }
          },
          child: Column(
            children: [
              PrimaryAppBarr(
                  appBarColor: AppColors.PRIMARY_COLOR,
                  imageColor: AppColors.WHITE_COLOR,
                  prefixColor: AppColors.BLACK,
                  middleFontSize: 20,
                  middleFontWeight: FontWeight.w600,
                  middlefontColor: AppColors.WHITE_COLOR,
                  centerText: "track_order".tr,
                  isImage: false,
                  isDivider: false,
                  prefixTap: () {
                    // if (Get.arguments['fromSuccess'] == false ||
                    //     Get.arguments['fromSuccess'] == null) {
                    Get.offAll(CustomBottomNavBar());
                    // } else {
                    //   Get.to(CustomBottomNavBar());

                    //   // Get.offAllNamed(Routes.foodDeliveryMain,
                    //   //     arguments: false);
                    // }
                  },
                  isPrefix: true,
                  suffix: GestureDetector(
                    onTap: () {
                      //  Get.to(const HelpView());
                    },
                    child: AppText(
                        text: 'Help'.tr,
                        color: AppColors.WHITE_COLOR,
                        size: 14),
                  ),
                  isSuffix: false),
              Expanded(
                child: Obx(() {
                  return controller.isLoading.isTrue ||
                          controller.isPolylineLoading.isTrue
                      ? customLoader(AppColors.PRIMARY_COLOR)
                      : SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: Column(
                            children: [
                              Obx(
                                () => controller.isLoading.value ||
                                        controller.isPolylineLoading.value
                                    ? Container(
                                        decoration: BoxDecoration(
                                          color: Colors.grey[200],
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              CircularProgressIndicator(),
                                              SizedBox(height: 16),
                                              Text(
                                                'Loading map...',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                    : SizedBox(
                                        height: Get.height / 2.7,
                                        child: GoogleMap(
                                          markers: controller.markers,
                                          polylines: controller.polylines,
                                          zoomControlsEnabled: false,
                                          //    polylines: controller.polyLineResult,
                                          initialCameraPosition: CameraPosition(
                                            target: LatLng(
                                              double.parse(controller
                                                  .orderDetails
                                                  .value!
                                                  .deliveryLat
                                                  .toString()),
                                              double.parse(controller
                                                  .orderDetails
                                                  .value!
                                                  .deliveryLong
                                                  .toString()),
                                            ),
                                            zoom: 14,
                                          ),
                                          myLocationEnabled: false,
                                          compassEnabled: false,
                                          zoomGesturesEnabled: true,
                                          mapToolbarEnabled: false,
                                          myLocationButtonEnabled: false,
                                          onMapCreated: (GoogleMapController
                                              mapController) {
                                            controller
                                                .onMapCreated(mapController);
                                            // if (widget.mapController == null) {
                                            // controller.detailMpController =
                                            //     mapController;
                                            // controller.detailMpController!
                                            //     .setMapStyle(controller.mapStyle);
                                            // } else {
                                            //   widget.mapController = controller;
                                            //   widget.mapController!.setMapStyle(_mapStyle);
                                            // }
                                          },
                                        )),
                              ),
                            ],
                          ),
                        );
                }),
              )
            ],
          ),
        ),
        bottomSheet: Obx(() {
          return controller.isLoading.isTrue
              ? const SizedBox.shrink()
              : controller.orderDetails.value == null
                  ? const SizedBox.shrink()
                  : trackFoodOrder(
                      context, controller.orderDetails.value!, controller);
        }));
  }
}

Widget trackFoodOrder(
    context, OrderDetail orderDetails, OrderDetailsController controller) {
  return RefreshIndicator(
    onRefresh: () {
      return controller.initializeData(context);
    },
    child: Container(
      height: Get.height / 2,
      width: Get.width,
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: AppBorderRadius.BORDER_RADIUS_12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  AppText(
                      text:
                          '${'order_number'.tr} ${orderDetails.id.toString()}',
                      size: AppDimensions.FONT_SIZE_17),
                  const Spacer(
                    flex: 1,
                  ),
                  SizedBox(
                    width: Get.width * 0.04,
                  ),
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
                  const Spacer(
                    flex: 2,
                  ),
                  orderDetails.status == 'pending' ||
                          orderDetails.status == 'cancelled' ||
                          orderDetails.status == 'completed'
                      ? const SizedBox.shrink()
                      : GestureDetector(
                          onTap: () {
                            // debugPrint(
                            //     "resturent image: ${LoggedInUserData.instance.restLogoBaseUrl}/${orderDetails.restaurantImage}");
                            // Get.to(() => ChatScren(
                            //       orderId: orderDetails.id.toString(),
                            //       myFcm: LoggedInUserData
                            //           .instance.userData!.deviceToken
                            //           .toString(),
                            //       targetFcmToken:
                            //           orderDetails.driverDeviceToken,
                            //       currentid: LoggedInUserData
                            //           .instance.userData!.id
                            //           .toString(),
                            //       image: orderDetails.status == "assign"
                            //           ? "${LoggedInUserData.instance.restLogoBaseUrl}/${orderDetails.restaurantImage}"
                            //           : "${ApiConstant.driverImageBaseUrl}${orderDetails.driverProfileImage}",
                            //       name: orderDetails.status == "assign"
                            //           ? orderDetails.restaurantName
                            //           : orderDetails.driverFirstName,
                            //       receiverId: orderDetails.status == "assign"
                            //           ? orderDetails.restaurantId.toString()
                            //           : orderDetails.driverId.toString(),
                            //       chatWithDriver:
                            //           !(orderDetails.status == "assign"),
                            //     ));
                          },
                          child: Column(
                            children: [
                              // AppText(
                              //     text: 'chat'.tr,
                              //     fontWeight: FontWeight.bold,
                              //     color: AppColors.PRIMARY_COLOR),
                              // Container(
                              //   width: 35,
                              //   height: 1,
                              //   color: AppColors.PRIMARY_COLOR,
                              // )
                            ],
                          ))
                ],
              ),
              vSizedBox(),
              // dateAndtimeWidget(
              //     date: HelperFunctions().getDateWithMonthName(
              //         date: orderDetails.createdAt),
              //     time: HelperFunctions().getTimeWithAmPm(
              //         date: orderDetails.createdAt)),
              Row(
                children: [
                  // AppCacheImageView(
                  //     imageUrl:
                  //         '${ApiConstant.imageBaseUrl}${orderDetails.restaurantImage}',
                  //     width: Get.height * 0.08,
                  //     height: Get.height * 0.08),
                  // hSizedBox(width: Get.width * 0.02),
                  // SizedBox(
                  //   width: Get.width * 0.5,
                  //   child: AppText(
                  //       text: orderDetails.restaurantName,
                  //       size: AppDimensions.FONT_SIZE_16,
                  //       fontWeight: FontWeight.w600),
                  // ),
                ],
              ),
              //  vSizedBox(),
              pickupDropOffWidget(
                  orderType: '',
                  pickUpAddress: orderDetails.pickupAddress,
                  dropOffAddress: orderDetails.deliveryAddress,
                  status: orderDetails.status),
              vSizedBox(height: Get.height * 0.01),
              OrrderSummary(orderData: orderDetails),
              vSizedBox(height: Get.height * 0.02),
              // orderDetails.status == 'completed'
              //     ? AppButton(
              //         buttonWidth: Get.width,
              //         buttonRadius: AppBorderRadius.BORDER_RADIUS_30,
              //         buttonName: 'Reorder'.tr,
              //         buttonColor: AppColors.PRIMARY_COLOR,
              //         textColor: AppColors.WHITE_COLOR,
              //         onTap: () {
              //           controller.reOrder(orderId: orderDetails.id.toString());
              //         })
              //       : const SizedBox.shrink(),
              vSizedBox(height: Get.height * 0.06),
            ],
          ),
        ),
      ),
    ),
  );
}
