// screens/order_summary_screen.dart
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:truck_dropp/app_modules/bottom_navigation_bar/bottom_navigation_bar.dart';
import 'package:truck_dropp/app_modules/create_delivery/controller/create_delivery_controller.dart';
import 'package:truck_dropp/app_modules/create_delivery/controller/delivery_route_controller.dart';
import 'package:truck_dropp/app_modules/create_delivery/model/additional_information_model.dart';
import 'package:truck_dropp/utils/Widgets/buy_now_pay_later.dart';
import 'package:truck_dropp/utils/loader/app_loader.dart' show customLoader;
import '../../../Utils/app_imports/app_imports.dart';
import '../../utils/app_imports/app_imports.dart';

class OrderSummaryScreen extends StatefulWidget {
  final PackageInformation additionalNotes;

  const OrderSummaryScreen({
    Key? key,
    required this.additionalNotes,
  }) : super(key: key);

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  final deliveryController = Get.isRegistered()
      ? Get.find<DeliveryController>()
      : Get.put(DeliveryController());
  final routeController = Get.isRegistered()
      ? Get.find<DeliveryRouteController>()
      : Get.put(DeliveryRouteController());

  @override
  void initState() {
    paymentController.getDefauldCard();
    super.initState();
  }

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildServiceSection(),
                        const SizedBox(height: 0),
                        _buildDeliveryDetailSection(),
                        const SizedBox(height: 10),
                        _buildPackageInformationSection(),
                        const SizedBox(height: 18),
                        _buildPaymentMethodSection(),
                        const SizedBox(height: 0),
                        _buildSummarySection(),
                        const SizedBox(height: 15),
                        _buildConfirmButton(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (isLoading) _buildLoadingOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      color: AppColors.PRIMARY_COLOR,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Get.back(),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 24,
              ),
            ),
            const Expanded(
              child: Text(
                'Order Summary',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceSection() {
    final selectedVehicle = routeController.getSelectedVehicle();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: AppCacheImageView(
                    imageUrl:
                        '${ApiConstant.imageBaseUrl + selectedVehicle?['image']}',
                    height: 100,
                    width: 100,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedVehicle?['name'] ?? 'Midsize',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        // AppText(
                        //   text:
                        //       "\$${double.tryParse(selectedVehicle?['price'] ?? '0')?.toStringAsFixed(2) ?? '0.00'}",
                        //   fontWeight: FontWeight.w700,
                        //   size: 16,
                        // ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selectedVehicle?['description'] ??
                          'Transport Larger items like Boxes, TV,\nAppliances or other materials',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryDetailSection() {
    final senderInfo = deliveryController.getSenderInfo();
    final receiverInfo = deliveryController.getReceiverInfo();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Delivery Detail',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF00A693),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                  Container(
                    width: 2,
                    height: 67,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: CustomPaint(
                      painter: DottedVerticalLinePainter(),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pickup',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      senderInfo?.name ?? 'Peter Parker',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      senderInfo?.address ??
                          '1339 Parkwood Blvd, Schenectady, United States',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF00A693),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Drop Off',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      receiverInfo?.name ?? 'Peter Parker',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      receiverInfo?.address ??
                          '1339 Parkwood Blvd, Schenectady, United States',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPackageInformationSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Package Information',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          _buildPackageInfoRow('Package Type',
              widget.additionalNotes.parcelType, Icons.category),
          const SizedBox(height: 8),
          _buildPackageInfoRow(
              'Weight',
              '${widget.additionalNotes.weight} ${widget.additionalNotes.weightUnit}',
              Icons.scale),
          const SizedBox(height: 8),
          _buildPackageInfoRow('Quantity', '${widget.additionalNotes.quantity}',
              Icons.inventory_2),
          if (widget.additionalNotes.additionalNotes != null &&
              widget.additionalNotes.additionalNotes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Additional Notes',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.additionalNotes.additionalNotes!,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Colors.grey[600],
              ),
            ),
          ],
          if (widget.additionalNotes.images.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Package Photos',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: widget.additionalNotes.images.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: FileImage(
                            File(widget.additionalNotes.images[index])),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPackageInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.PRIMARY_COLOR,
        ),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  String formatCardNumber(String cardNumber) {
    if (cardNumber.length >= 4) {
      return '**** **** **** ${cardNumber.substring(cardNumber.length - 4)}';
    }
    return '**** **** **** ****';
  }

  Widget _buildPaymentMethodSection() {
    return Obx(() {
      final defaultCard = paymentController.selectedCard.value;
      final hasDefaultCard = defaultCard != null;

      return paymentController.isLoading.value
          ? Center(
              child: customLoader(AppColors.PRIMARY_COLOR),
            )
          : InkWell(
              onTap: () {
                Get.bottomSheet(
                  BuyNowPayLaterBottomSheet(),
                );
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withAlpha(10),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // ✅ FIXED: Only show card icon when card exists
                        hasDefaultCard && defaultCard.paymentIcon.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: defaultCard.paymentIcon,
                                height: 30,
                                width: 30,
                                fit: BoxFit.contain,
                                placeholder: (context, url) => Container(
                                  width: 30,
                                  height: 30,
                                  child: customLoader(
                                      AppColors.PRIMARY_COLOR_LIGHT),
                                ),
                                errorWidget: (context, url, error) => Icon(
                                  Icons.payment_outlined,
                                  color: AppColors.PRIMARY_COLOR,
                                  size: 30,
                                ),
                              )
                            : Icon(
                                Icons.payment_outlined,
                                color: AppColors.PRIMARY_COLOR,
                                size: 30,
                              ),
                        SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              text: hasDefaultCard
                                  ? defaultCard.customerAccount
                                  : 'select_payment_method'.tr,
                              color: AppColors.BLACK,
                              size: 16,
                              fontWeight: FontWeight.w500,
                            ),
                            // ✅ FIXED: Only show card number when card exists
                            hasDefaultCard && defaultCard.cardNo != null
                                ? AppText(
                                    text: formatCardNumber(
                                        defaultCard.cardNo.toString()),
                                    color: AppColors.GRAY,
                                    size: 14,
                                    fontWeight: FontWeight.w400,
                                  )
                                : SizedBox.shrink()
                          ],
                        ),
                      ],
                    ),
                    Spacer(),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            );
    });
  }

  // Widget _buildSummarySection() {
  //   final selectedVehicle = routeController.getSelectedVehicle();

  //   // Get the calculated fare from the selected vehicle
  //   final basePrice =
  //       double.tryParse(selectedVehicle?['price']?.toString() ?? '0') ?? 0.0;
  //   const serviceFee = 0.0;
  //   final subtotal = basePrice;
  //   final total = subtotal;

  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(8),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         const Text(
  //           'Order Summary',
  //           style: TextStyle(
  //             fontSize: 16,
  //             fontWeight: FontWeight.w600,
  //             color: Colors.black,
  //           ),
  //         ),
  //         const SizedBox(height: 16),

  //         // Distance and Duration Info
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Row(
  //               children: [
  //                 Icon(
  //                   Icons.route,
  //                   size: 18,
  //                   color: AppColors.PRIMARY_COLOR,
  //                 ),
  //                 const SizedBox(width: 8),
  //                 Obx(() => Text(
  //                       'Distance: ${routeController.distance.value}',
  //                       style: TextStyle(
  //                         fontSize: 13,
  //                         fontWeight: FontWeight.w500,
  //                         color: Colors.grey[700],
  //                       ),
  //                     )),
  //               ],
  //             ),
  //             Obx(() => Text(
  //                   'Time: ${routeController.duration.value}',
  //                   style: TextStyle(
  //                     fontSize: 13,
  //                     fontWeight: FontWeight.w500,
  //                     color: Colors.grey[700],
  //                   ),
  //                 )),
  //           ],
  //         ),
  //         const SizedBox(height: 12),
  //         Divider(color: Colors.grey[300], thickness: 1),
  //         const SizedBox(height: 12),

  //         // Price Breakdown
  //         _buildSummaryRow('Subtotal', subtotal),
  //         const SizedBox(height: 8),
  //         // Uncomment if you want to show service fee
  //         // _buildSummaryRow('Service Fee', serviceFee),
  //         // const SizedBox(height: 12),

  //         Divider(color: Colors.grey[300], thickness: 1),
  //         const SizedBox(height: 8),

  //         // Total
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             const Text(
  //               'Total Estimated Fare',
  //               style: TextStyle(
  //                 fontSize: 18,
  //                 fontWeight: FontWeight.w700,
  //                 color: Colors.black,
  //               ),
  //             ),
  //             Text(
  //               '\$${total.toStringAsFixed(2)}',
  //               style: TextStyle(
  //                 fontSize: 18,
  //                 fontWeight: FontWeight.w700,
  //                 color: AppColors.PRIMARY_COLOR,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildSummaryRow(String label, double amount) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //     children: [
  //       Text(
  //         label,
  //         style: TextStyle(
  //           fontSize: 14,
  //           fontWeight: FontWeight.w500,
  //           color: Colors.grey[700],
  //         ),
  //       ),
  //       Text(
  //         '\$${amount.toStringAsFixed(2)}',
  //         style: const TextStyle(
  //           fontSize: 14,
  //           fontWeight: FontWeight.w600,
  //           color: Colors.black,
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildSummarySection() {
    final selectedVehicle = routeController.getSelectedVehicle();

    // Calculate fare the same way as SelectVehicleScreen
    double baseFare =
        double.tryParse(selectedVehicle?['baseFare']?.toString() ?? '0') ?? 0;
    double distanceUnit =
        double.tryParse(selectedVehicle?['distanceUnit']?.toString() ?? '0') ??
            0;
    double timeUnit =
        double.tryParse(selectedVehicle?['timeUnit']?.toString() ?? '0') ?? 0;

    // Get actual distance and time from controller
    String distanceStr = routeController.distance.value.isNotEmpty
        ? routeController.distance.value
        : '0 km';
    double actualDistanceKm =
        double.tryParse(distanceStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

    // Convert kilometers to miles (1 km = 0.621371 miles)
    double actualDistance = actualDistanceKm * 0.621371;

    // Extract time
    String durationStr = routeController.duration.value.isNotEmpty
        ? routeController.duration.value
        : '0 mins';
    double actualTime =
        double.tryParse(durationStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

    // Calculate total fare: baseFare + (distance * distanceUnit) + (time * timeUnit)
    double distanceFare = actualDistance * distanceUnit;
    double timeFare = actualTime * timeUnit;
    double totalFare = baseFare + distanceFare + timeFare;

    const serviceFee = 0.0;
    final subtotal = totalFare;
    final total = subtotal + serviceFee;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),

          // Distance and Duration Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.route,
                    size: 18,
                    color: AppColors.PRIMARY_COLOR,
                  ),
                  const SizedBox(width: 8),
                  Obx(() => Text(
                        'Distance: ${routeController.distance.value}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[700],
                        ),
                      )),
                ],
              ),
              Obx(() => Text(
                    'Time: ${routeController.duration.value}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[700],
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.grey[300], thickness: 1),
          const SizedBox(height: 12),

          // Price Breakdown
          _buildSummaryRow('Subtotal', subtotal),
          const SizedBox(height: 8),
          // Uncomment if you want to show service fee
          // _buildSummaryRow('Service Fee', serviceFee),
          // const SizedBox(height: 12),

          Divider(color: Colors.grey[300], thickness: 1),
          const SizedBox(height: 8),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Estimated Fare',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.PRIMARY_COLOR,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmButton() {
    return Obx(() => routeController.isOrderLoading.value
        ? Center(
            child: customLoader(AppColors.PRIMARY_COLOR),
          )
        : Container(
            width: Get.width,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.PRIMARY_COLOR,
              borderRadius: BorderRadius.circular(25),
            ),
            child: ElevatedButton(
              onPressed: _handleConfirmOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.PRIMARY_COLOR,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text(
                'Confirm Order',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ));
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black54,
      child: const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF00A693),
        ),
      ),
    );
  }

  // ============================================
// FIXED: _handleConfirmOrder method
// ============================================

  Future<void> _handleConfirmOrder() async {
    if (paymentController.selectedCard.value == null) {
      appToastView(title: 'Please Select Payment Method');
      return;
    }

    final selectedVehicle = routeController.getSelectedVehicle();

    try {
      // ✅ Calculate fare the SAME way as _buildSummarySection
      double baseFare =
          double.tryParse(selectedVehicle?['baseFare']?.toString() ?? '0') ?? 0;
      double distanceUnit = double.tryParse(
              selectedVehicle?['distanceUnit']?.toString() ?? '0') ??
          0;
      double timeUnit =
          double.tryParse(selectedVehicle?['timeUnit']?.toString() ?? '0') ?? 0;

      // Get actual distance and time from controller
      String distanceStr = routeController.distance.value.isNotEmpty
          ? routeController.distance.value
          : '0 km';
      double actualDistanceKm =
          double.tryParse(distanceStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

      // Convert kilometers to miles (1 km = 0.621371 miles)
      double actualDistance = actualDistanceKm * 0.621371;

      // Extract time
      String durationStr = routeController.duration.value.isNotEmpty
          ? routeController.duration.value
          : '0 mins';
      double actualTime =
          double.tryParse(durationStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

      // Calculate total fare: baseFare + (distance * distanceUnit) + (time * timeUnit)
      double distanceFare = actualDistance * distanceUnit;
      double timeFare = actualTime * timeUnit;
      double totalFare = baseFare + distanceFare + timeFare;

      const serviceFee = 0.0;
      final subtotal = totalFare;
      final total = subtotal + serviceFee;

      // ✅ Now use the calculated values
      if (paymentController.selectedCard.value!.id != 0) {
        debugPrint('....................click');
        debugPrint('....................Base Fare: $baseFare');
        debugPrint('....................Distance Fare: $distanceFare');
        debugPrint('....................Time Fare: $timeFare');
        debugPrint('....................Subtotal: $subtotal');
        debugPrint('....................Total: $total');

        routeController.placeOrder(
          additionalInformation: widget.additionalNotes,
          total: total.toStringAsFixed(2),
          serviceFee: serviceFee.toStringAsFixed(2),
          subtotal: subtotal.toStringAsFixed(2),
        );
      } else {
        debugPrint('....................click else');
        appToastView(title: 'Please Select Payment Method');
      }
    } catch (e) {
      debugPrint('Error in _handleConfirmOrder: $e');
      appToastView(title: 'An error occurred');
    }
  }
}

class DottedVerticalLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2;

    const double dashHeight = 3;
    const double dashSpace = 3;
    double currentY = 0;

    while (currentY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, currentY),
        Offset(size.width / 2, currentY + dashHeight),
        paint,
      );
      currentY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
