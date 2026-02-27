import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

import '../../../utils/Widgets/buy_now_pay_later.dart';
import '../../../utils/loader/app_loader.dart';

class UserPaymentCards extends StatefulWidget {
  const UserPaymentCards({super.key});

  @override
  State<UserPaymentCards> createState() => _UserPaymentCardsState();
}

class _UserPaymentCardsState extends State<UserPaymentCards> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      paymentController.getCustomerCardsList();
      super.initState();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.WHITE_COLOR,
        title: AppText(
            text: 'User Payments Cards'.tr,
            size: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.BLACK),
      ),
      body: Container(
        width: Get.width,
        decoration: BoxDecoration(
          color: AppColors.WHITE_COLOR,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
          ),
        ),
        child: Padding(
          padding:
              const EdgeInsets.only(top: 20.0, bottom: 40, right: 20, left: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Obx(() {
                if (paymentController.isCardLoading.value) {
                  return Expanded(
                    child: Center(child: customLoader(AppColors.PRIMARY_COLOR)),
                  );
                }

                if (paymentController.customerSavedCardsList.isEmpty) {
                  return Expanded(
                    child: Center(
                      child: AppText(
                        text: "No saved cards found".tr,
                        color: AppColors.BLACK,
                        fontWeight: FontWeight.w500,
                        size: 16,
                      ),
                    ),
                  );
                }

                // Debug print
                debugPrint(
                    'Total cards in list: ${paymentController.customerSavedCardsList.length}');

                return Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 10),
                    itemCount: paymentController.customerSavedCardsList.length,
                    itemBuilder: (context, index) {
                      debugPrint('Building card item at index: $index');

                      final card =
                          paymentController.customerSavedCardsList[index];

                      // Check if essential card data is valid
                      if (card.customerAccount.isEmpty ||
                          card.cardNo.toString().isEmpty) {
                        debugPrint('Card at index $index has invalid data');
                        return const SizedBox.shrink();
                      }

                      final isSelected =
                          paymentController.selectedCardId.value == card.id;

                      return GestureDetector(
                        onTap: () {
                          paymentController.setDefaultCard(card.id);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.LIGHT_GREY_COLOR
                                  : AppColors.LIGHT_GREY_COLOR,
                              width: isSelected ? 1 : 1,
                            ),
                            color: isSelected
                                ? Colors.transparent
                                : Colors.transparent,
                          ),
                          child: Row(
                            children: [
                              // Payment icon with better error handling
                              Container(
                                width: 40,
                                height: 30,
                                child: card.paymentIcon.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: card.paymentIcon,
                                        height: 30,
                                        width: 30,
                                        fit: BoxFit.contain,
                                        placeholder: (context, url) =>
                                            Container(
                                          width: 30,
                                          height: 30,
                                          child: customLoader(
                                              AppColors.PRIMARY_COLOR_LIGHT),
                                        ),
                                        errorWidget: (context, url, error) {
                                          debugPrint(
                                              'Error loading image for card $index: $error');
                                          return Icon(
                                            Icons.credit_card,
                                            color: AppColors.GRAY,
                                            size: 30,
                                          );
                                        },
                                      )
                                    : Icon(
                                        Icons.credit_card,
                                        color: AppColors.GRAY,
                                        size: 30,
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      text: card.customerAccount,
                                      color: AppColors.BLACK,
                                      size: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    const SizedBox(height: 4),
                                    AppText(
                                      text: formatCardNumber(
                                          card.cardNo.toString()),
                                      color: AppColors.GRAY,
                                      size: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ],
                                ),
                              ),
                              // Delete Menu Button
                              PopupMenuButton<String>(
                                icon: Icon(
                                  Icons.more_vert,
                                  color: AppColors.GRAY,
                                  size: 24,
                                ),
                                color: AppColors.WHITE_COLOR,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                onSelected: (value) async {
                                  if (value == 'delete') {
                                    // Show confirmation dialog
                                    //   bool? confirm = await Get.dialog<bool>(
                                    //     AlertDialog(
                                    //       backgroundColor: AppColors.WHITE_COLOR,
                                    //       shape: RoundedRectangleBorder(
                                    //         borderRadius:
                                    //             BorderRadius.circular(12),
                                    //       ),
                                    //       title: AppText(
                                    //         text: 'Delete Card'.tr,
                                    //         size: 18,
                                    //         fontWeight: FontWeight.w600,
                                    //         color: AppColors.BLACK,
                                    //       ),
                                    //       content: AppText(
                                    //         text:
                                    //             'Are you sure you want to delete this card?'
                                    //                 .tr,
                                    //         size: 14,
                                    //         fontWeight: FontWeight.w400,
                                    //         color: AppColors.GRAY,
                                    //       ),
                                    //       actions: [
                                    //         TextButton(
                                    //           onPressed: () =>
                                    //               Get.back(result: false),
                                    //           child: AppText(
                                    //             text: 'Cancel'.tr,
                                    //             size: 14,
                                    //             fontWeight: FontWeight.w500,
                                    //             color: AppColors.GRAY,
                                    //           ),
                                    //         ),
                                    //         TextButton(
                                    //           onPressed: () =>
                                    //               Get.back(result: true),
                                    //           child: AppText(
                                    //             text: 'Delete'.tr,
                                    //             size: 14,
                                    //             fontWeight: FontWeight.w600,
                                    //             color: Colors.red,
                                    //           ),
                                    //         ),
                                    //       ],
                                    //     ),
                                    //   );

                                    //   if (confirm == true) {
                                    //     await paymentController
                                    //         .deleteCustomerCard(card.id);
                                    //     // Refresh the list after deletion
                                    //     paymentController.getCustomerCardsList();
                                    //   }
                                    // }
                                    await paymentController
                                        .deleteCustomerCard(card.id);
                                    // Refresh the list after deletion
                                    paymentController.getCustomerCardsList();
                                  }
                                },
                                itemBuilder: (BuildContext context) => [
                                  PopupMenuItem<String>(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        AppText(
                                          text: 'Delete Card'.tr,
                                          size: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.red,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
              const SizedBox(height: 20),
              // Add New Card Button
              Obx(
                () => paymentController.isLoading.value
                    ? Center(
                        child: customLoader(AppColors.PRIMARY_COLOR),
                      )
                    : GestureDetector(
                        onTap: () {
                          paymentController.displayPaymentSheet(context);
                        },
                        child: Container(
                          width: Get.width,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.LIGHT_GREY_COLOR.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: AppColors.LIGHT_GREY_COLOR),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_card_rounded,
                                color: AppColors.PRIMARY_COLOR,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              AppText(
                                text: 'Add New Card'.tr,
                                size: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.BLACK,
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
