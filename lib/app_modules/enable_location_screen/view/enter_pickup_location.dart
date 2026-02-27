import 'package:get/get.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/app_modules/address/controller/address_controller.dart';

import '../../../Utils/app_imports/app_imports.dart';
import '../../../utils/Widgets/map/delivery_map.dart';
import '../../../utils/Widgets/primary_app_bar.dart';
// import '../../google_map/app_map_view.dart';
// import '../../google_map/controller/google_location_controller.dart';
// import '../../pickup_location/widgets/delivery_map.dart';
import '../controller/google_map_controller.dart';

class EnterPickupLocation extends StatefulWidget {
  EnterPickupLocation({
    Key? key,
  }) : super(key: key);

  @override
  State<EnterPickupLocation> createState() => _EnterPickupLocationState();
}

class _EnterPickupLocationState extends State<EnterPickupLocation> {
  final enterLocationController = Get.isRegistered()
      ? Get.find<LocationController>()
      : Get.put(LocationController());

  final addressController = Get.put(AddressController());

  @override
  Widget build(BuildContext context) {
    // var isGetLocationForDelivery = Get.arguments;
    return SafeArea(
      top: false,
      child: Scaffold(
        body: Column(
          children: [
            PrimaryAppBarr(
              appBarColor: AppColors.PRIMARY_COLOR,
              imageColor: AppColors.WHITE_COLOR,
              prefixColor: AppColors.BLACK,
              middleFontSize: 20,
              middleFontWeight: FontWeight.w600,
              middlefontColor: AppColors.WHITE_COLOR,
              centerText: 'search_location'.tr,
              isImage: false,
              isDivider: false,
              isPrefix: true,
            ),
            Expanded(child: Obx(() {
              return enterLocationController.isLoading.isTrue
                  ? customLoader(AppColors.PRIMARY_COLOR)
                  : Padding(
                      padding: AppPaddings.defaultPadding,
                      child: Column(
                        children: [
                          Obx(() {
                            return AppTextField(
                                borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                                hint: enterLocationController
                                        .addressController.value.text.isEmpty
                                    ? "search_location".tr
                                    : enterLocationController
                                        .addressController.value.text
                                        .toString(),
                                onChanged: (val) {
                                  if (val != '') {
                                    enterLocationController.updateStatus(true);
                                    enterLocationController
                                        .updateLocationTile(true);
                                    enterLocationController.findPlaces(
                                        placeName: val);
                                  } else {
                                    enterLocationController.updateStatus(false);
                                    enterLocationController
                                        .updateLocationTile(false);
                                  }
                                },
                                controller: enterLocationController
                                    .addressController.value,
                                isSuffix: true,
                                suffixIcon: enterLocationController
                                            .checkController.value ==
                                        false
                                    ? const SizedBox.shrink()
                                    : InkWell(
                                        onTap: () {
                                          enterLocationController
                                              .addressController
                                              .value
                                              .text = '';
                                          enterLocationController
                                              .updateStatus(false);
                                          enterLocationController
                                              .updateLocationTile(false);
                                        },
                                        child: Icon(
                                          Icons.close,
                                          color: AppColors.GRAY,
                                        ),
                                      ));
                          }),
                          // vSizedBox(),
                          // InkWell(
                          //   onTap: () {
                          //     enterLocationController.getCurrentLocation(
                          //         isRoute: Get.arguments ?? true);
                          //     enterLocationController.updateLocationTile(false);
                          //   },
                          //   child: Row(
                          //     children: [
                          //       SvgPicture.asset(AppImages.currentLocationSvg),
                          //       hSizedBox(width: Get.width * 0.02),
                          //       AppText(
                          //           text: 'current_location'.tr,
                          //           size: 16,
                          //           fontWeight: FontWeights.medium),
                          //       const Spacer(),
                          //       // Obx(() {
                          //       //   return enterLocationController.isLoading.isTrue
                          //       //       ? SpinKitThreeBounce(
                          //       //           color: AppColors.PRIMARY_COLOR,
                          //       //           size: 20.0,
                          //       //         )
                          //       //       : const SizedBox.shrink();
                          //       // })
                          //     ],
                          //   ),
                          // ),
                          vSizedBox(),
                          Expanded(
                            child: Stack(
                              children: [
                                Obx(() {
                                  return DeliveryMap(
                                    initialLat:
                                        enterLocationController.lat.value == 0.0
                                            ? null
                                            : enterLocationController.lat.value,
                                    initialLong: enterLocationController
                                                .lang.value ==
                                            0.0
                                        ? null
                                        : enterLocationController.lang.value,
                                    isEdit:
                                        Get.arguments != null ? true : false,
                                    mapChanges: (String address, double lat,
                                        double long) {
                                      enterLocationController.updateLatLong(
                                          lat, long);
                                      enterLocationController
                                          .updateAddressLocation(address);

                                      // addressController.updateAddressLatLong(
                                      //     lat, long, address);
                                      debugPrint('this is address $address');
                                    },
                                  );
                                }),
                                Obx(() {
                                  return enterLocationController
                                          .showSearch.value
                                      ? ListView.builder(
                                          shrinkWrap: true,
                                          padding: EdgeInsets.zero,
                                          physics:
                                              const BouncingScrollPhysics(),
                                          itemCount: enterLocationController
                                              .placePredictionsList.length,
                                          itemBuilder: (context, i) {
                                            return Container(
                                              decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .cardColor),
                                              child: PredTile(
                                                placePredictions:
                                                    enterLocationController
                                                        .placePredictionsList[i],
                                                ontap: () async {
                                                  enterLocationController
                                                      .updateFromMap(false);
                                                  FocusManager
                                                      .instance.primaryFocus
                                                      ?.unfocus();
                                                  enterLocationController
                                                      .updateLocationTile(
                                                          false);
                                                  await enterLocationController
                                                      .getLatLongWithPlaceId(
                                                          enterLocationController
                                                              .placePredictionsList[
                                                                  i]
                                                              .place_id
                                                              .toString());

                                                  // await box.write(
                                                  //     'addressName',
                                                  //     enterLocationController
                                                  //         .placePredictionsList[i]);

                                                  // enterLocationController
                                                  //     .updateAddressLocation(
                                                  //         '${enterLocationController.placePredictionsList[i].main_text}, ${enterLocationController.placePredictionsList[i].secondary_text}');
                                                },
                                              ),
                                            );
                                          })
                                      : Container();
                                }),
                              ],
                            ),
                          ),
                          vSizedBox(),
                          Obx(() {
                            return enterLocationController.showSearch.value
                                ? const SizedBox.shrink()
                                : AppButton(
                                    paddingButton: 1,
                                    iconImage: AppImages.phone,
                                    isCenter: true,
                                    buttonWidth: Get.width,
                                    buttonRadius: BorderRadius.circular(100),
                                    buttonName: 'use_this_location'.tr,
                                    buttonColor: AppColors.PRIMARY_COLOR,
                                    textColor: AppColors.WHITE_COLOR,
                                    onTap: () {
                                      //   setState(() {});
                                      Get.back(result: {
                                        'address': enterLocationController
                                            .userSelectedLocation.value,
                                        'lat':
                                            enterLocationController.lat.value,
                                        'lng':
                                            enterLocationController.lang.value
                                      });
                                    });
                          })
                        ],
                      ),
                    );
            })),
            // Padding(
            //   padding: AppPaddings.defaultPadding,
            //   child: AppButton(
            //       buttonWidth: Get.width,
            //       buttonRadius: AppBorderRadius.BORDER_RADIUS_30,
            //       buttonName: 'continue'.tr,
            //       buttonColor: AppColors.PRIMARY_COLOR,
            //       textColor: AppColors.WHITE_COLOR,
            //       onTap: () {
            //         if (isGetLocationForDelivery ?? false) {
            //           if (enterLocationController.lat.value != 0.0) {
            //             Get.back(result: {
            //               'address': enterLocationController
            //                   .userSelectedLocation.value,
            //               'lat': enterLocationController.lat.value,
            //               'lng': enterLocationController.lang.value
            //             });
            //           }
            //         } else {
            //           Get.toNamed(Routes.dashBoard);
            //         }
            //       }),
            // ),
            vSizedBox()
          ],
        ),
      ),
    );
  }
}

class PredTile extends StatelessWidget {
  final PlacePredictions placePredictions;
  VoidCallback ontap;

  PredTile({Key? key, required this.placePredictions, required this.ontap})
      : super(key: key);

  // final searchRestaurant = Get.put(SearchByRadiusController());
  @override
  Widget build(BuildContext context) {
    // final _addressController = Get.put(_AddressNameSearchFood());
    var size = MediaQuery.of(context).size;
    return ListTile(
        contentPadding: EdgeInsets.zero,
        onTap: ontap,
        subtitle: AppText(
          text: placePredictions.secondary_text.toString(),
          size: 12,
        ),
        title: AppText(
          text: placePredictions.main_text.toString(),
          size: 16,
        ),
        leading: CircleAvatar(
          radius: 15,
          backgroundColor: AppColors.PRIMARY_COLOR,
          child: Icon(
            Icons.location_on_rounded,
            color: AppColors.WHITE_COLOR,
            size: size.height * 0.02,
          ),
        ));
  }
}

class PlacePredictions {
  String? secondary_text;
  String? main_text;
  String? place_id;

  PlacePredictions({this.main_text, this.place_id, this.secondary_text});

  PlacePredictions.fromJson(Map<String, dynamic> json) {
    place_id = json["place_id"];
    main_text = json["structured_formatting"]["main_text"];
    secondary_text = json["structured_formatting"]["secondary_text"];
  }
}
