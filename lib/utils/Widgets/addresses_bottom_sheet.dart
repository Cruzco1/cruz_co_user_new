// import 'package:truck_dropp/utils/Widgets/warning_bottomsheet.dart';
//
// import '../../Utils/app_imports/app_imports.dart';
// import '../../app_modules/address/controller/address_controller.dart';
// import '../../app_modules/address/view/address_screen.dart';
//
// Widget addressBottomSheet(context,
//     {String title = '',
//     String des = '',
//     VoidCallback? cancelTap,
//     VoidCallback? confirmTap,
//     bool isDescription = false}) {
//   final addressController = Get.put(AddressController());
//   var isEdit = true;
//   return Container(
//     decoration: BoxDecoration(
//       borderRadius: AppBorderRadius.BORDER_RADIUS_12,
//       color: Theme.of(context).cardColor,
//     ),
//     child: Padding(
//       padding: const EdgeInsets.all(12.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Align(
//             alignment: Alignment.center,
//             child: Container(
//               height: 3,
//               width: 50,
//               decoration: BoxDecoration(
//                   color: AppColors.PRIMARY_COLOR,
//                   borderRadius: AppBorderRadius.BORDER_RADIUS_05),
//             ),
//           ),
//           vSizedBox(),
//           AppText(
//               text: 'Select your address',
//               fontWeight: FontWeight.w600,
//               size: AppDimensions.FONT_SIZE_20,
//               textAlign: TextAlign.center),
//           AppText(
//               text: 'PLease select any address for delivery',
//               fontWeight: FontWeight.w400,
//               size: AppDimensions.FONT_SIZE_16,
//               textAlign: TextAlign.center),
//           vSizedBox(),
//           ListView.builder(
//               itemCount: addressController.userAddresses.length,
//               padding: EdgeInsets.zero,
//               shrinkWrap: true,
//               physics: const BouncingScrollPhysics(),
//               itemBuilder: (BuildContext context, int index) {
//                 return addressWidget(context,
//                     deleteTap: () {
//                       Get.bottomSheet(warningBottomSheet(context,
//                           title: "onAddressDelete".tr, cancelTap: () {
//                         Get.back();
//                       }, confirmTap: () {
//                         addressController.deleteAddress(addressController
//                             .userAddresses[index].id
//                             .toString());
//                       }));
//                     },
//                     editTap: () {
//                       debugPrint(
//                           "-------- is edit ${addressController.isEditAddress.value.toString()}");
//                       addressController.updateAddressIdFunction(
//                           addressController.userAddresses[index].id.toString());
//                       addressController.updateIsEditAddress(true);
//                       Get.toNamed(Routes.addAddressScreen, arguments: isEdit);
//                     },
//                     addressData: addressController.userAddresses[index],
//                     onTap: () {
//                       addressController.selectedAddress.value =
//                           addressController.userAddresses[index].id;
//                     });
//               }),
//           vSizedBox(height: Get.height * 0.2),
//           AppButton(
//               buttonWidth: Get.width,
//               buttonName: 'Add New Address',
//               buttonColor: AppColors.PRIMARY_COLOR,
//               textColor: AppColors.WHITE_COLOR,
//               onTap: () {}),
//           vSizedBox(height: Get.height * 0.04),
//         ],
//       ),
//     ),
//   );
// }
