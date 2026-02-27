import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:truck_dropp/app_modules/address/controller/address_controller.dart';
// import 'package:truck_dropp/app_modules/pickup_location/widgets/delivery_map.dart';

import '../../../Utils/Loader/app_loader.dart';
import '../../../Utils/app_imports/app_imports.dart';
// import '../../help/view/help_view.dart';
import '../../../utils/Widgets/map/delivery_map.dart';
import '../../../utils/Widgets/primary_app_bar.dart';
import '../model/user_address_model.dart';

class AddAddress extends StatefulWidget {
  AddAddress({super.key});

  @override
  State<AddAddress> createState() => _AddAddressState();
}

class _AddAddressState extends State<AddAddress> {
  final addressController = Get.put(AddressController());
  AddressClass? data;

  @override
  void initState() {
    debugPrint('argument coming ${Get.arguments}');
    addressController.zipcodeController.clear();
    addressController.cityController.clear();
    addressController.streetTextController.clear();
    // if (Get.arguments != null) {
    //   if (mounted) {
    //     setState(() {
    //       data = Get.arguments;
    //       addressController.zipcodeController.text =
    //           data!.postCode == '' ? 'N/A' : data!.postCode;
    //       addressController.cityController.text =
    //           data!.city == '' ? 'N/A' : data!.city;
    //     });
    //   }
    // }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // var isEdit = Get.arguments;

    debugPrint('argument coming $data');
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: false,
                  expandedHeight: Get.height / 1.5,
                  automaticallyImplyLeading: false,
                  flexibleSpace: Stack(
                    children: [
                      FlexibleSpaceBar(
                          collapseMode: CollapseMode.parallax,
                          background: DeliveryMap(
                            initialLat:
                                addressController.addressLat.value == 0.0
                                    ? null
                                    : addressController.addressLat.value,
                            initialLong:
                                addressController.addressLng.value == 0.0
                                    ? null
                                    : addressController.addressLng.value,
                            addressData: data,
                            isEdit: Get.arguments != null ? true : false,
                            mapChanges:
                                (String address, double lat, double long) {
                              addressController.updateAddressLatLong(
                                  lat, long, address);
                              debugPrint('this is address $address');
                            },
                          )),
                      Positioned(
                        bottom: -10,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(40),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Container(
                    // height: MediaQuery.of(context).size.height / 1.11,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                        color: AppColors.WHITE_COLOR,
                        borderRadius: AppBorderRadius.BORDER_RADIUS_12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: Alignment.center,
                            child: Container(
                              height: 3,
                              width: 50,
                              decoration: BoxDecoration(
                                  color: AppColors.PRIMARY_COLOR,
                                  borderRadius:
                                      AppBorderRadius.BORDER_RADIUS_05),
                            ),
                          ),
                          vSizedBox(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                           
                              AppText(
                                  text: 'Address'.tr,
                                  fontWeight: FontWeight.w500,
                                  size: AppDimensions.FONT_SIZE_18),
                              // SizedBox(
                              //   height: Get.height * 0.01,
                              // ),
                              Container(
                                decoration: BoxDecoration(
                                    borderRadius:
                                        AppBorderRadius.BORDER_RADIUS_10,
                                    border: Border.all(
                                        color: AppColors.TRANSPARENT_COLOR)),
                                padding: const EdgeInsets.only(top: 14),
                                child: GestureDetector(
                                  onTap: () async {
                                    var data = await Get.toNamed(
                                        Routes.enterPickupLocation,
                                        arguments: false);
                                    if (data != null) {
                                      addressController.updateAddressLatLong(
                                          data['lat'],
                                          data['lng'],
                                          data['address']);
                                      setState(() {});
                                    }
                                  },
                                  child: AppTextField(
                                    isEnabled: false,
                                    isPrefix: true,
                                    borderRadius:
                                        AppBorderRadius.BORDER_RADIUS_10,
                                    hint:
                                        '3235 Royal Ln. mesa, new jersy 34567',
                                    icon: Padding(
                                      padding: EdgeInsets.only(
                                          left: 14.0,
                                          right: 14,
                                          bottom: 14,
                                          top: GetPlatform.isIOS
                                              ? Get.height * .015
                                              : 0),
                                      child: SvgPicture.asset(
                                        AppImages.pinSvg,
                                        color: AppColors.BLACK,
                                      ),
                                    ),
                                    maxLines: 1,
                                    controller:
                                        addressController.addressTextController,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: Get.height * 0.02,
                              ),
               
                            ],
                          ),
                          // SizedBox(
                          //   height: Get.height * 0.02,
                          // ),
                          AppText(
                              text: 'lable_as'.tr,
                              fontWeight: FontWeight.w500,
                              size: AppDimensions.FONT_SIZE_18),
                          SizedBox(
                            height: Get.height * 0.01,
                          ),
                          Row(
                            children: [
                              for (int i = 0; i < labelList.length; i++) ...{
                                Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: Obx(() {
                                    return GestureDetector(
                                      onTap: () {
                                        addressController.selectedLabel.value =
                                            i;
                                        addressController
                                            .updateTitle(labelList[i]);
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                            borderRadius: AppBorderRadius
                                                .BORDER_RADIUS_10,
                                            color: addressController
                                                        .selectedLabel.value ==
                                                    i
                                                ? AppColors.PRIMARY_COLOR
                                                : AppColors.WHITE_COLOR,
                                            border: Border.all(
                                              color: addressController
                                                          .selectedLabel
                                                          .value ==
                                                      i
                                                  ? AppColors.WHITE_COLOR
                                                  : AppColors.GRAY
                                                      .withOpacity(.2),
                                            )),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8.0, horizontal: 12),
                                          child: AppText(
                                              text: "${labelList[i]}".tr,
                                              color: addressController
                                                          .selectedLabel
                                                          .value ==
                                                      i
                                                  ? AppColors.WHITE_COLOR
                                                  : AppColors.BLACK,
                                              fontWeight: FontWeight.w500,
                                              size: AppDimensions.FONT_SIZE_16),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              },
                            ],
                          ),
                          SizedBox(
                            height: Get.height * 0.06,
                          ),
                          Obx(() {
                            return addressController.isLoading.isTrue
                                ? customLoader(AppColors.PRIMARY_COLOR)
                                : AppButton(
                                    buttonWidth: Get.width,
                                    buttonName: "save_and_continue".tr,
                                    buttonColor: AppColors.PRIMARY_COLOR,
                                    textColor: AppColors.WHITE_COLOR,
                                    buttonRadius:
                                        AppBorderRadius.BORDER_RADIUS_30,
                                    onTap: () async {
                                      addressController.addUserAddress(
                                        isEdit: Get.arguments == null
                                            ? false
                                            : true,
                                      );
                                    });
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              top: 0,
              right: 0,
              left: 0,
              child: PrimaryAppBarr(
                  appBarColor: AppColors.PRIMARY_COLOR,
                  imageColor: AppColors.WHITE_COLOR,
                  prefixColor: AppColors.BLACK,
                  middleFontSize: 20,
                  middleFontWeight: FontWeight.w600,
                  middlefontColor: AppColors.WHITE_COLOR,
                  centerText: Get.arguments == null
                      ? "add_address".tr
                      : 'edit_address'.tr,
                  isImage: false,
                  isDivider: false,
                  isPrefix: true,
                  suffix: InkWell(
                    onTap: () {
                    //  Get.to(const HelpView());
                    },
                    child: AppText(
                        text: 'Help'.tr,
                        color: AppColors.WHITE_COLOR,
                        size: 14),
                  ),
                  isSuffix: true),
            ),
          ],
        ),
      ),
    );
  }
}

List labelList = [
  "Home",
  "Work",
  "Other",
];
