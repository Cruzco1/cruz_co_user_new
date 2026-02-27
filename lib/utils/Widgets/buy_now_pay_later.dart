import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
// import 'package:truck_dropp/app_modules/cart/controller/cart_controller.dart';
// import 'package:truck_dropp/app_modules/cart/view/subscription_plan.dart';
import 'package:truck_dropp/utils/loader/app_loader.dart';

import '../../../../utils/app_imports/app_imports.dart';
// import '../../app_modules/cart/controller/local_cart_controller.dart';

class BuyNowPayLaterBottomSheet extends StatefulWidget {
  const BuyNowPayLaterBottomSheet({
    super.key,
   // required this.cartController,
  });

// final CartController cartController;

  @override
  State<BuyNowPayLaterBottomSheet> createState() =>
      _BuyNowPayLaterBottomSheetState();
}

class _BuyNowPayLaterBottomSheetState extends State<BuyNowPayLaterBottomSheet> {
  @override
  void initState() {
    paymentController.getCustomerCardsList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
            AppText(
              text: 'chose_one_please'.tr,
              size: 20,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(height: 20),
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
                                      placeholder: (context, url) => Container(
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
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: AppColors.PRIMARY_COLOR,
                              size: 24,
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
                          border: Border.all(color: AppColors.LIGHT_GREY_COLOR),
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
    );
  }

  // Helper method to format card number
}

String formatCardNumber(String cardNumber) {
  if (cardNumber.length >= 4) {
    return '**** **** **** ${cardNumber.substring(cardNumber.length - 4)}';
  }
  return '**** **** **** ****';
}
