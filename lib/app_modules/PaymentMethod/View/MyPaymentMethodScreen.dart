// import 'package:get/get.dart';
// import 'package:truck_dropp/Utils/Loader/app_loader.dart';
// import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
// import 'package:truck_dropp/app_modules/PaymentMethod/View/paymentCard.dart';
//
// import '../Controller/payment_controller.dart';
// import 'AddCardScreen.dart';
//
// class MyPaymentMethodScreen extends StatefulWidget {
//   MyPaymentMethodScreen({Key? key}) : super(key: key);
//
//   @override
//   State<MyPaymentMethodScreen> createState() => _MyPaymentMethodScreenState();
// }
//
// class _MyPaymentMethodScreenState extends State<MyPaymentMethodScreen> {
//   final controller = Get.put(PaymentController());
//
//   @override
//   void initState() {
//     controller.getCustomerCardsList();
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         body: Obx(() => controller.isLoading.isTrue
//             ? customLoader(AppColors.PRIMARY_COLOR)
//             : SafeArea(
//                 bottom: false,
//                 top: false,
//                 child: Stack(
//                   children: [
//                     Column(
//                       children: [
//                         PrimaryAppBarr(
//                           isPrefix: true,
//                           prefixColor: AppColors.BLACK,
//                           centerText: 'my_card'.tr,
//                           middleFontSize: AppDimensions.FONT_SIZE_20,
//                           middlefontColor: AppColors.WHITE_COLOR,
//                           appBarColor: AppColors.PRIMARY_COLOR,
//                         ),
//                         Container(
//                             width: Get.width,
//                             height: Get.height / 1.3,
//                             decoration: BoxDecoration(
//                               color: AppColors.WHITE_COLOR,
//                             ),
//                             child: Padding(
//                               padding: AppPaddings.defaultPadding,
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Obx(() {
//                                     return Expanded(
//                                       child: controller
//                                               .customerSavedCardsList.isEmpty
//                                           ? Center(
//                                               child: Column(
//                                               children: [
//                                                 vSizedBox(
//                                                     height: Get.height * 0.04),
//                                                 Image.asset(
//                                                     AppImages.cardEmpty),
//                                                 SizedBox(
//                                                   height: Get.height * 0.04,
//                                                 ),
//                                                 Padding(
//                                                   padding: const EdgeInsets
//                                                       .symmetric(
//                                                       horizontal: 12.0),
//                                                   child: AppText(
//                                                     text: 'secure_payments_des'
//                                                         .tr,
//                                                     textAlign: TextAlign.center,
//                                                   ),
//                                                 )
//                                               ],
//                                             ))
//                                           : ListView.builder(
//                                               physics:
//                                                   const BouncingScrollPhysics(),
//                                               padding: EdgeInsets.zero,
//                                               itemCount: controller
//                                                   .customerSavedCardsList
//                                                   .length,
//                                               itemBuilder:
//                                                   (BuildContext context,
//                                                       index) {
//                                                 return InkWell(
//                                                   onTap: () async {
//                                                     //showLoaderDialog(context);
//                                                     await controller
//                                                         .setDefauldCard(controller
//                                                                 .customerSavedCardsList[
//                                                             index]);
//                                                   },
//                                                   child: paymentCard(
//                                                     value: controller
//                                                         .customerSavedCardsList[
//                                                             index]
//                                                         .cardNo
//                                                         .toString(),
//                                                     defaultCard: controller
//                                                                 .customerSavedCardsList[
//                                                                     index]
//                                                                 .defaultCard ==
//                                                             '1'
//                                                         ? true
//                                                         : false,
//                                                     trailing: GestureDetector(
//                                                         onTap: () {
//                                                           controller.deleteCustomerCard(
//                                                               controller
//                                                                   .customerSavedCardsList[
//                                                                       index]
//                                                                   .paymentId
//                                                                   .toString());
//                                                         },
//                                                         child: Icon(
//                                                           Icons.delete,
//                                                           color: AppColors
//                                                               .RED_COLOR,
//                                                         )),
//                                                   ),
//                                                 );
//                                               }),
//                                     );
//                                   }),
//                                   //SizedBox(height: Get.height * 0.01),
//
//                                   // .marginOnly(bottom: 16),
//                                 ],
//                               ),
//                             ))
//                       ],
//                     ),
//                     Padding(
//                       padding: EdgeInsets.only(bottom: Get.height * .025),
//                       child: Align(
//                         alignment: Alignment.bottomCenter,
//                         child: GestureDetector(
//                           onTap: () {
//                             cardNumberController.text = '';
//
//                             Get.to(AddCard());
//                           },
//                           child: grayContainer(
//                               containerColor: AppColors.PRIMARY_COLOR,
//                               child: Padding(
//                                 padding: AppPaddings.vertical,
//                                 child: Row(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Icon(
//                                       Icons.add,
//                                       size: 22,
//                                       color: AppColors.WHITE_COLOR,
//                                     ),
//                                     SizedBox(
//                                       width: Get.width * 0.05,
//                                     ),
//                                     AppText(
//                                         text: 'add_payment_method'.tr,
//                                         size: AppDimensions.FONT_SIZE_16,
//                                         color: AppColors.WHITE_COLOR)
//                                   ],
//                                 ),
//                               )),
//                         ),
//                       ),
//                     )
//                   ],
//                 ),
//               )));
//   }
// }
//
// Widget grayContainer(
//     {required Widget child,
//     BorderRadius? radius,
//     Color? containerColor,
//     bool isPadding = true}) {
//   return Container(
//     margin: isPadding
//         ? AppPaddings.horizontal + EdgeInsets.only(top: Get.height * 0.03)
//         : null,
//     width: Get.width,
//     decoration: BoxDecoration(
//         color: containerColor ?? AppColors.GRAY.withOpacity(0.15),
//         borderRadius: radius ?? AppBorderRadius.BORDER_RADIUS_20,
//         boxShadow: containerColor != AppColors.WHITE_COLOR
//             ? null
//             : [
//                 BoxShadow(
//                     color: AppColors.GRAY.withOpacity(.1),
//                     blurRadius: 5,
//                     offset: const Offset(2, 2),
//                     spreadRadius: 2)
//               ]),
//     child: child,
//   );
// }
