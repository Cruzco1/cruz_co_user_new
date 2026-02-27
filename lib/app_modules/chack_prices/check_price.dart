import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';

import '../../utils/loader/app_loader.dart';
import '../create_delivery/controller/delivery_route_controller.dart';
import '../enable_location_screen/controller/google_map_controller.dart';
import '../enable_location_screen/view/enter_pickup_location.dart';

class CheckPriceScreen extends StatefulWidget {
  const CheckPriceScreen({super.key});

  @override
  State<CheckPriceScreen> createState() => _CheckPriceScreenState();
}

class _CheckPriceScreenState extends State<CheckPriceScreen> {
  late final DeliveryRouteController controller;
  final locationController = Get.isRegistered<LocationController>()
      ? Get.find<LocationController>()
      : Get.put(LocationController());

  // Destination controller for second text field
  final destinationController = TextEditingController();
  final RxBool isDestinationFieldActive = false.obs;

  // Add these missing variables
  final RxBool showDestinationSearch = false.obs;
  final RxString activeSearchField = ''.obs;

  @override
  void initState() {
    if (!Get.isRegistered<DeliveryRouteController>()) {
      controller = Get.put(DeliveryRouteController());
    } else {
      controller = Get.find<DeliveryRouteController>();
    }
    super.initState();
  }

  @override
  void dispose() {
    destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      appBar: AppBar(
        backgroundColor: AppColors.WHITE_COLOR,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.BLACK),
          onPressed: () => Get.back(),
        ),
        title: AppText(
          text: 'Check Price',
          fontWeight: FontWeight.w600,
          size: 18,
          color: AppColors.BLACK,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Location Input Fields
            _buildLocationInputs(),

            // Search Results for Pickup
            _buildSearchResults(),

            // Search Results for Destination
            _buildDestinationSearchResults(),

            const SizedBox(height: 24),

            // Vehicle Options
            _buildVehicleOptions(),

            // Fare Details - only show if both locations selected and vehicle selected
            Obx(() => _buildFareDetails()),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInputs() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.WHITE_COLOR,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.GRAY.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Current Location Field
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.PRIMARY_COLOR,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(() {
                  return AppTextField(
                    borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                    hint:
                        locationController.addressController.value.text.isEmpty
                            ? "Enter pickup location".tr
                            : locationController.addressController.value.text,
                    onChanged: (val) {
                      if (val != '') {
                        locationController.updateStatus(true);
                        locationController.updateLocationTile(true);
                        locationController.findPlaces(placeName: val);
                        activeSearchField.value = 'pickup';
                        showDestinationSearch.value = false;
                      } else {
                        locationController.updateStatus(false);
                        activeSearchField.value = '';
                        _clearRouteData();
                      }
                    },
                    onTap: () {
                      activeSearchField.value = 'pickup';
                      showDestinationSearch.value = false;
                    },
                    controller: locationController.addressController.value,
                    isSuffix: true,
                    suffixIcon: locationController.checkController.value ==
                            false
                        ? const SizedBox.shrink()
                        : InkWell(
                            onTap: () {
                              locationController.addressController.value.text =
                                  '';
                              locationController.updateStatus(false);
                              activeSearchField.value = '';
                              _clearRouteData();
                            },
                            child: Icon(Icons.close, color: AppColors.GRAY),
                          ),
                  );
                }),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Dotted line between fields
          Container(
            margin: const EdgeInsets.only(left: 6),
            child: Column(
              children: List.generate(
                  3,
                  (index) => Container(
                        width: 2,
                        height: 4,
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.GRAY.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      )),
            ),
          ),

          const SizedBox(height: 16),

          // Destination Field
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.GRAY,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(() {
                  return AppTextField(
                    borderRadius: AppBorderRadius.BORDER_RADIUS_05,
                    hint: "Enter destination".tr,
                    controller: destinationController,
                    onChanged: (val) {
                      isDestinationFieldActive.value = val.isNotEmpty;
                      if (val.isNotEmpty) {
                        locationController.findPlaces(placeName: val);
                        activeSearchField.value = 'destination';
                        showDestinationSearch.value = true;
                        // Don't calculate route here, only when user selects from list
                      } else {
                        showDestinationSearch.value = false;
                        activeSearchField.value = '';
                        _clearRouteData();
                      }
                    },
                    onTap: () {
                      activeSearchField.value = 'destination';
                      if (destinationController.text.isNotEmpty) {
                        showDestinationSearch.value = true;
                        locationController.findPlaces(
                            placeName: destinationController.text);
                      }
                    },
                    isSuffix: true,
                    suffixIcon: !isDestinationFieldActive.value
                        ? const SizedBox.shrink()
                        : InkWell(
                            onTap: () {
                              destinationController.clear();
                              isDestinationFieldActive.value = false;
                              showDestinationSearch.value = false;
                              activeSearchField.value = '';
                              _clearRouteData();
                            },
                            child: Icon(Icons.close, color: AppColors.GRAY),
                          ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return Obx(() {
      if (!locationController.showSearch.value ||
          activeSearchField.value != 'pickup') {
        return const SizedBox.shrink();
      }

      return Container(
        margin: const EdgeInsets.only(top: 8),
        constraints: BoxConstraints(
          maxHeight: Get.height * 0.3,
          minHeight: 0,
        ),
        decoration: BoxDecoration(
          color: AppColors.WHITE_COLOR,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.GRAY.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: AppColors.GRAY.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: locationController.placePredictionsList.isEmpty
            ? Container(
                height: 50,
                alignment: Alignment.center,
                child: AppText(
                  text: 'No results found'.tr,
                  color: AppColors.GRAY,
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  itemCount: locationController.placePredictionsList.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: AppColors.GRAY.withOpacity(0.3),
                  ),
                  itemBuilder: (context, i) {
                    return Material(
                      color: AppColors.WHITE_COLOR,
                      child: InkWell(
                        onTap: () async {
                          await _selectPickupLocation(i);
                        },
                        child: PredTile(
                          placePredictions:
                              locationController.placePredictionsList[i],
                          ontap: () async {
                            await _selectPickupLocation(i);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
      );
    });
  }

  Widget _buildDestinationSearchResults() {
    return Obx(() {
      if (!showDestinationSearch.value ||
          activeSearchField.value != 'destination') {
        return const SizedBox.shrink();
      }

      return Container(
        margin: const EdgeInsets.only(top: 8),
        constraints: BoxConstraints(
          maxHeight: Get.height * 0.3,
          minHeight: 0,
        ),
        decoration: BoxDecoration(
          color: AppColors.WHITE_COLOR,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.GRAY.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: AppColors.GRAY.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: locationController.placePredictionsList.isEmpty
            ? Container(
                height: 50,
                alignment: Alignment.center,
                child: AppText(
                  text: 'No results found'.tr,
                  color: AppColors.GRAY,
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  itemCount: locationController.placePredictionsList.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: AppColors.GRAY.withOpacity(0.3),
                  ),
                  itemBuilder: (context, i) {
                    return Material(
                      color: AppColors.WHITE_COLOR,
                      child: InkWell(
                        onTap: () async {
                          await _selectDestinationLocation(i);
                        },
                        child: PredTile(
                          placePredictions:
                              locationController.placePredictionsList[i],
                          ontap: () async {
                            await _selectDestinationLocation(i);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
      );
    });
  }

  Future<void> _selectPickupLocation(int index) async {
    final selectedPlace = locationController.placePredictionsList[index];

    // Update pickup location text field
    locationController.addressController.value.text =
        selectedPlace.main_text.toString() ?? '';
    debugPrint('...............................');
    // Hide search results
    locationController.updateStatus(false);
    activeSearchField.value = '';

    // If both locations are selected, calculate route
    if (destinationController.text.isNotEmpty) {
      _calculateRoute();
    }
  }

  Future<void> _selectDestinationLocation(int index) async {
    final selectedPlace = locationController.placePredictionsList[index];

    // Update destination text field
    destinationController.text = selectedPlace.main_text.toString() ?? '';
    isDestinationFieldActive.value = true;

    // Hide search results
    showDestinationSearch.value = false;
    activeSearchField.value = '';

    // If both locations are selected, calculate route
    if (locationController.addressController.value.text.isNotEmpty) {
      _calculateRoute();
    }
  }

  Widget _buildFareDetails() {
    // Only show if vehicle is selected AND route data is available
    if (controller.selectedVehicleIndex.value < 0 ||
        controller.distance.value.isEmpty ||
        controller.duration.value.isEmpty) {
      return const SizedBox.shrink();
    }

    final selectedVehicle =
        controller.vehicleOptions[controller.selectedVehicleIndex.value];

    // Extract numeric values for calculation
    double baseFare =
        double.tryParse(selectedVehicle['baseFare']?.toString() ?? '0') ?? 0;
    double distanceUnit =
        double.tryParse(selectedVehicle['distanceUnit']?.toString() ?? '0') ??
            0;
    double timeUnit =
        double.tryParse(selectedVehicle['timeUnit']?.toString() ?? '0') ?? 0;

    // Get actual distance and time from controller
    String distanceStr = controller.distance.value;
    double actualDistanceKm =
        double.tryParse(distanceStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

    // Convert kilometers to miles (1 km = 0.621371 miles)
    double actualDistance = actualDistanceKm * 0.621371;

    String durationStr = controller.duration.value;
    double actualTime =
        double.tryParse(durationStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

    // Calculate total fare: baseFare + (distance * distanceUnit) + (time * timeUnit)
    double distanceFare = actualDistance * distanceUnit;
    double timeFare = actualTime * timeUnit;
    double totalFare = baseFare + distanceFare + timeFare;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.PRIMARY_COLOR.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.PRIMARY_COLOR.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            text: 'Fare Breakdown',
            fontWeight: FontWeight.w600,
            size: 16,
            color: AppColors.BLACK,
          ),
          const SizedBox(height: 12),

          _buildInfoRow('Base Fare', '\$${baseFare.toStringAsFixed(2)}'),
          const SizedBox(height: 8),

          _buildInfoRow('Distance (${actualDistance.toStringAsFixed(1)} miles)',
              '\$${distanceFare.toStringAsFixed(2)}'),
          const SizedBox(height: 8),

          _buildInfoRow('Time (${actualTime.toInt()} mins)',
              '\$${timeFare.toStringAsFixed(2)}'),

          const Divider(height: 24),

          _buildInfoRow(
            'Total Estimated Fare',
            '\$${totalFare.toStringAsFixed(2)}',
            isPrice: true,
            isBold: true,
          ),

          const SizedBox(height: 12),

          // Trip Details
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.GRAY.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      text: 'Distance',
                      fontWeight: FontWeight.w500,
                      size: 14,
                      color: AppColors.GRAY,
                    ),
                    AppText(
                      text: '${actualDistance.toStringAsFixed(1)} miles',
                      fontWeight: FontWeight.w600,
                      size: 14,
                      color: AppColors.BLACK,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      text: 'Estimated Time',
                      fontWeight: FontWeight.w500,
                      size: 14,
                      color: AppColors.GRAY,
                    ),
                    AppText(
                      text: durationStr,
                      fontWeight: FontWeight.w600,
                      size: 14,
                      color: AppColors.BLACK,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Note
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.PRIMARY_COLOR.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: AppColors.PRIMARY_COLOR,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppText(
                    text:
                        'Final fare may vary based on actual distance, time, and traffic conditions',
                    fontWeight: FontWeight.w400,
                    size: 12,
                    color: AppColors.PRIMARY_COLOR,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Book Now Button
          SizedBox(
            width: Get.width,
            child: ElevatedButton(
              onPressed: () {
                // Navigate to booking screen or show booking dialog
                Get.snackbar(
                  'Booking',
                  'Proceeding with booking...',
                  backgroundColor: AppColors.PRIMARY_COLOR,
                  colorText: AppColors.WHITE_COLOR,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.PRIMARY_COLOR,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: AppText(
                text: 'Book Now - \$${totalFare.toStringAsFixed(2)}',
                color: AppColors.WHITE_COLOR,
                fontWeight: FontWeight.w600,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value,
      {bool isPrice = false, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: AppText(
            text: label,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            size: isBold ? 15 : 14,
            color: isBold ? AppColors.BLACK : AppColors.GRAY,
          ),
        ),
        AppText(
          text: value,
          fontWeight: isPrice || isBold ? FontWeight.w700 : FontWeight.w500,
          size: isPrice || isBold ? 16 : 14,
          color: isPrice ? AppColors.PRIMARY_COLOR : AppColors.BLACK,
        ),
      ],
    );
  }

  Widget _buildVehicleOptions() {
    return Obx(() {
      if (controller.isVehicleLoading.value) {
        return Container(
          padding: const EdgeInsets.all(40),
          child: Center(
            child: Column(
              children: [
                customLoader(AppColors.PRIMARY_COLOR),
                const SizedBox(height: 16),
                AppText(
                  text: 'Loading vehicles...',
                  fontWeight: FontWeight.w500,
                  size: 14,
                  color: AppColors.GRAY,
                ),
              ],
            ),
          ),
        );
      }

      if (controller.vehicleOptions.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(40),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 48,
                  color: AppColors.GRAY,
                ),
                const SizedBox(height: 16),
                AppText(
                  text: 'No vehicles available',
                  fontWeight: FontWeight.w500,
                  size: 16,
                  color: AppColors.GRAY,
                ),
                const SizedBox(height: 8),
                AppText(
                  text: 'Please try again later',
                  fontWeight: FontWeight.w400,
                  size: 14,
                  color: AppColors.GRAY,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => controller.getVehiclesApi(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.PRIMARY_COLOR,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: AppText(
                    text: 'Retry',
                    color: AppColors.WHITE_COLOR,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            text: 'Select Vehicle',
            fontWeight: FontWeight.w600,
            size: 16,
            color: AppColors.BLACK,
          ),
          const SizedBox(height: 12),
          ...List.generate(
            controller.vehicleOptions.length,
            (index) {
              final vehicle = controller.vehicleOptions[index];
              final isSelected = controller.selectedVehicleIndex.value == index;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.PRIMARY_COLOR
                      : AppColors.WHITE_COLOR,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.PRIMARY_COLOR
                        : AppColors.GRAY.withOpacity(0.2),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.PRIMARY_COLOR.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: AppColors.GRAY.withOpacity(0.1),
                            blurRadius: 5,
                            offset: const Offset(2, 2),
                          ),
                        ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => controller.selectVehicle(index),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // Vehicle image
                          Container(
                            width: 80,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: _buildVehicleImage(vehicle, isSelected),
                            ),
                          ),

                          const SizedBox(width: 16),

                          // Vehicle details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(
                                  text: vehicle['name'] ?? '',
                                  fontWeight: FontWeight.w600,
                                  size: 16,
                                  color: isSelected
                                      ? AppColors.WHITE_COLOR
                                      : AppColors.BLACK,
                                ),
                                const SizedBox(height: 4),
                                AppText(
                                  text: vehicle['description'] ?? '',
                                  fontWeight: FontWeight.w400,
                                  size: 12,
                                  color: isSelected
                                      ? AppColors.WHITE_COLOR.withOpacity(0.8)
                                      : AppColors.GRAY,
                                  maxLines: 2,
                                ),
                                const SizedBox(height: 8),
                                AppText(
                                  text:
                                      'Base Fare: \$${vehicle['baseFare'] ?? '0'}',
                                  fontWeight: FontWeight.w500,
                                  size: 14,
                                  color: isSelected
                                      ? AppColors.WHITE_COLOR
                                      : AppColors.PRIMARY_COLOR,
                                ),
                              ],
                            ),
                          ),

                          // Selection indicator
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: AppColors.WHITE_COLOR,
                              size: 24,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      );
    });
  }

  Widget _buildVehicleImage(Map<String, dynamic> vehicle, bool isSelected) {
    String? imageUrl = vehicle['image'];

    if (imageUrl != null && imageUrl.startsWith('uploads/')) {
      return AppCacheImageView(
        imageUrl: '${ApiConstant.imageBaseUrl + imageUrl}',
        height: 60,
        width: 80,
      );
    } else if (imageUrl != null && imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _buildDefaultVehicleIcon(vehicle['name'], isSelected);
        },
      );
    } else {
      return _buildDefaultVehicleIcon(vehicle['name'], isSelected);
    }
  }

  Widget _buildDefaultVehicleIcon(String? vehicleName, bool isSelected) {
    IconData iconData;

    switch (vehicleName?.toLowerCase()) {
      case 'car':
        iconData = Icons.directions_car;
        break;
      case 'midsize':
        iconData = Icons.airport_shuttle;
        break;
      case 'truck':
      case 'box truck':
        iconData = Icons.local_shipping;
        break;
      default:
        iconData = Icons.local_shipping;
    }

    return Center(
      child: Icon(
        iconData,
        size: 40,
        color: isSelected ? AppColors.WHITE_COLOR : AppColors.PRIMARY_COLOR,
      ),
    );
  }

  // Helper methods
  void _calculateRoute() {
    // This should call your controller method to calculate route
    // between pickup and destination
    if (locationController.addressController.value.text.isNotEmpty &&
        destinationController.text.isNotEmpty) {
      // Call your route calculation API
      controller.calculateRouteUsingGoogleMaps(
        pickup: locationController.addressController.value.text,
        destination: destinationController.text,
      );
    }
  }

  void _clearRouteData() {
    // Clear route data when locations are cleared
    controller.distance.value = '';
    controller.duration.value = '';
    controller.selectedVehicleIndex.value = -1;
  }
}
