import 'package:get/get.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
import 'package:truck_dropp/app_modules/address/controller/address_controller.dart';
import 'package:truck_dropp/utils/Widgets/primary_app_bar.dart' show PrimaryAppBarr;
import 'package:truck_dropp/utils/Widgets/warning_bottomsheet.dart';

import '../model/user_address_model.dart';

class AddressScreen extends StatefulWidget {
  AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final addressController = Get.put(AddressController());

  var isEdit = true;
  @override
  void initState() {
    super.initState();
    addressController.getUsersAddress();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SafeArea(
      top: false,
      child: Column(
        children: [
          PrimaryAppBarr(
            isPrefix: true,
            prefixColor: AppColors.BLACK,
            centerText: "my_address".tr,
            middleFontSize: AppDimensions.FONT_SIZE_20,
            middlefontColor: AppColors.WHITE_COLOR,
            appBarColor: AppColors.PRIMARY_COLOR,
          ),
          Expanded(
            child: Obx(() {
              return addressController.isLoading.isTrue
                  ? customLoader(AppColors.PRIMARY_COLOR)
                  : addressController.userAddresses.isEmpty
                      ? Center(
                          child: Image.asset(
                          AppImages.emptyView,
                          scale: 5,
                        ))
                      : SingleChildScrollView(
                          child: Padding(
                            padding: AppPaddings.defaultPadding,
                            child: Column(
                              children: [
                                ListView.builder(
                                    itemCount:
                                        addressController.userAddresses.length,
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    physics: const BouncingScrollPhysics(),
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      return addressWidget(context,
                                          deleteTap: () {
                                            Get.bottomSheet(warningBottomSheet(
                                                title: "onAddressDelete".tr,
                                                cancelTap: () {
                                                  Get.back();
                                                },
                                                confirmTap: () {
                                                  Get.back();
                                                  addressController
                                                      .deleteAddress(
                                                          addressController
                                                              .userAddresses[
                                                                  index]
                                                              .id
                                                              .toString());
                                                }));
                                          },
                                          editTap: () {
                                            debugPrint(
                                                "-------- is edit ${addressController.isEditAddress.value.toString()}");
                                            addressController.fillAddressInfo(
                                                addressData: addressController
                                                    .userAddresses[index]);

                                            addressController
                                                .updateAddressIdFunction(
                                                    addressController
                                                        .userAddresses[index].id
                                                        .toString());
                                            addressController
                                                .updateIsEditAddress(true);
                                            addressController
                                                    .addressTextController
                                                    .text =
                                                addressController
                                                    .userAddresses[index]
                                                    .completeAddress;

                                            Get.toNamed(Routes.addAddressScreen,
                                                arguments: addressController
                                                    .userAddresses[index]);
                                          },
                                          addressData: addressController
                                              .userAddresses[index],
                                          onTap: () {
                                            addressController
                                                    .selectedAddress.value =
                                                addressController
                                                    .userAddresses[index].id;
                                          });
                                    }),
                              ],
                            ),
                          ),
                        );
            }),
          ),
          Padding(
            padding: AppPaddings.defaultPadding,
            child: AppButton(
                buttonWidth: Get.width,
                buttonRadius: AppBorderRadius.BORDER_RADIUS_100,
                buttonName: 'addNewAddress'.tr,
                buttonColor: AppColors.PRIMARY_COLOR,
                textColor: AppColors.WHITE_COLOR,
                onTap: () async {
                  addressController.fillAddressInfo();
                  Get.toNamed(Routes.addAddressScreen);
                }),
          ),
          vSizedBox()
        ],
      ),
    ));
  }
}

Widget addressWidget(context,
    {VoidCallback? onTap,
    AddressClass? addressData,
    VoidCallback? deleteTap,
    VoidCallback? editTap}) {
  final addressController = Get.put(AddressController());
  return GestureDetector(
    onTap: onTap,
    child: Container(
      color: Theme.of(context).cardColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                AppImages.pinSvg,
                height: Get.height * 0.025,
                color: AppColors.BLACK,
              ),
              hSizedBox(width: Get.width * 0.02),
              AppText(
                text: addressData!.title.tr,
                fontWeight: FontWeight.w600,
                size: AppDimensions.FONT_SIZE_18,
              ),
              const Spacer(),
              GestureDetector(
                onTap: deleteTap,
                child: Container(
                  decoration: BoxDecoration(
                      color: AppColors.GRAY.withOpacity(.2),
                      border: Border.all(color: AppColors.LIGHT_GREY_COLOR),
                      borderRadius: AppBorderRadius.BORDER_RADIUS_05),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.delete,
                      color: AppColors.RED_COLOR,
                    ),
                  ),
                ),
              ),
              hSizedBox(width: Get.width * 0.02),
              GestureDetector(
                onTap: editTap,
                child: Container(
                  decoration: BoxDecoration(
                      color: AppColors.PRIMARY_COLOR,
                      border: Border.all(color: AppColors.LIGHT_GREY_COLOR),
                      borderRadius: AppBorderRadius.BORDER_RADIUS_05),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.edit,
                      color: AppColors.WHITE_COLOR,
                    ),
                  ),
                ),
              ),
            ],
          ),
          // AppText(
          //   text: addressData.userId.toString(),
          //   fontWeight: FontWeight.w500,
          //   size: AppDimensions.FONT_SIZE_18,
          // ),
          // vSizedBox(height: Get.height * 0.005),
          // AppText(
          //   text: addressData.phone,
          //   fontWeight: FontWeight.w400,
          //   color: AppColors.GRAY,
          //   size: AppDimensions.FONT_SIZE_16,
          // ),
          vSizedBox(height: Get.height * 0.005),
          Row(
            children: [
              SizedBox(
                width: Get.width * 0.7,
                child: AppText(
                  maxLines: 2,
                  text: addressData.completeAddress ??
                      '4140 Parker Rd. Allentown, New Mexico 31332',
                  fontWeight: FontWeight.w400,
                  color: AppColors.GRAY,
                  size: AppDimensions.FONT_SIZE_16,
                ),
              ),
              const Spacer(),
              // Obx(() {
              //   return addressController.selectedAddress.value == addressData.id
              //       ? Container(
              //           decoration: BoxDecoration(
              //             color: AppColors.PRIMARY_COLOR,
              //             shape: BoxShape.circle,
              //             border: Border.all(color: AppColors.LIGHT_GREY_COLOR),
              //           ),
              //           child: Padding(
              //             padding: const EdgeInsets.all(8.0),
              //             child: Icon(
              //               Icons.check,
              //               color: AppColors.WHITE_COLOR,
              //               size: Get.height * 0.02,
              //             ),
              //           ),
              //         )
              //       : const SizedBox.shrink();
              // })
            ],
          ),
          // vSizedBox()
        ],
      ),
    ),
  );
}
