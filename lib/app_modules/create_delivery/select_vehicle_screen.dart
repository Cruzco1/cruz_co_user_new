// screens/delivery_route_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:truck_dropp/utils/loader/app_loader.dart';
import '../../../Utils/app_imports/app_imports.dart';
import '../../../utils/Widgets/primary_app_bar.dart';
import 'controller/delivery_route_controller.dart';
import 'package:flutter/services.dart';

class SelectVehicleScreen extends StatefulWidget {
  const SelectVehicleScreen({super.key});

  @override
  State<SelectVehicleScreen> createState() => _SelectVehicleScreenState();
}

class _SelectVehicleScreenState extends State<SelectVehicleScreen> {
  late final DeliveryRouteController controller;
  GoogleMapController? mapController;
  late String _mapStyle;

  @override
  void initState() {
    super.initState();

    // Load custom map style
    rootBundle.loadString('assets/images/uber.json').then((string) {
      _mapStyle = string;
    });

    // Ensure DeliveryRouteController exists
    if (!Get.isRegistered<DeliveryRouteController>()) {
      controller = Get.put(DeliveryRouteController());
    } else {
      controller = Get.find<DeliveryRouteController>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      body: Obx(() {
        if (controller.pickupLocation.value == null ||
            controller.deliveryLocation.value == null) {
          return Center(child: customLoader(AppColors.PRIMARY_COLOR));
        }

        return CustomScrollView(
          slivers: [
            // SliverAppBar with flexible map
            SliverAppBar(
              expandedHeight: Get.height * 0.5, // 50% of screen height
              pinned: true,
              floating: false,
              backgroundColor: AppColors.PRIMARY_COLOR,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: AppColors.WHITE_COLOR,
                ),
                onPressed: () => Get.back(),
              ),
              title: AppText(
                text: 'Select Vehicle',
                fontWeight: FontWeight.w600,
                size: 18,
                color: AppColors.WHITE_COLOR,
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  children: [
                    // Google Map
                    GoogleMap(
                      onMapCreated: (GoogleMapController mapController) {
                        this.mapController = mapController;
                        controller.setMapController(mapController);
                        mapController.setMapStyle(_mapStyle);
                      },
                      initialCameraPosition: CameraPosition(
                        target: controller.pickupLocation.value!,
                        zoom: 12,
                      ),
                      markers: controller.markers.toSet(),
                      polylines: controller.polylines.toSet(),
                      zoomControlsEnabled: false,
                      myLocationButtonEnabled: false,
                      compassEnabled: false,
                      mapToolbarEnabled: false,
                    ),
                    // Gradient overlay for better text visibility
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 120,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.3),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Vehicle Selection Content
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.WHITE_COLOR,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Handle bar
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      height: 4,
                      width: 40,
                      decoration: BoxDecoration(
                        color: AppColors.GRAY.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          AppText(
                            text: 'What kind of Service are you looking for?',
                            fontWeight: FontWeight.w600,
                            size: AppDimensions.FONT_SIZE_16,
                            color: AppColors.BLACK,
                          ),
                          const SizedBox(height: 20),

                          // Vehicle list with loading state
                          _buildVehicleOptions(),

                          // Fare Details - Shows when vehicle is selected
                          Obx(() => _buildFareDetails()),

                          const SizedBox(height: 20),

                          // Continue button
                          _buildContinueButton(),

                          // Bottom padding for safe area
                          SizedBox(
                            height: MediaQuery.of(context).padding.bottom + 20,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildVehicleOptions() {
    return Obx(() {
      // Show loading indicator while fetching vehicles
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

      // Show vehicles list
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
        children: List.generate(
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
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => controller.selectVehicle(index),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        // Vehicle image - Left side
                        Container(
                          width: 130,
                          height: 90,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            // color: isSelected
                            //     ? AppColors.WHITE_COLOR.withOpacity(0.1)
                            //     : AppColors.GRAY.withOpacity(0.1),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _buildVehicleImage(vehicle, isSelected),
                          ),
                        ),

                        // Vehicle Details - Right side
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: AppText(
                                        text: vehicle['name'] ?? '',
                                        fontWeight: FontWeight.w600,
                                        size: AppDimensions.FONT_SIZE_16,
                                        color: isSelected
                                            ? AppColors.WHITE_COLOR
                                            : AppColors.BLACK,
                                      ),
                                    ),
                                    // AppText(
                                    //   text: "${vehicle['price'] ?? '0'}",
                                    //   fontWeight: FontWeight.w700,
                                    //   size: 18,
                                    //   color: isSelected
                                    //       ? AppColors.WHITE_COLOR
                                    //       : AppColors.PRIMARY_COLOR,
                                    // ),
                                  ],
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
                                const SizedBox(height: 6),
                                Row(
                                  children: [],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildVehicleImage(Map<String, dynamic> vehicle, bool isSelected) {
    String? imageUrl = vehicle['image'];

    // Check if it's a network image (API response)
    if (imageUrl != null && imageUrl.startsWith('uploads/')) {
      // Construct full URL - adjust this based on your API base URL
      //  String fullImageUrl = 'https://your-api-base-url.com/$imageUrl';
      return AppCacheImageView(
        imageUrl: '${ApiConstant.imageBaseUrl + imageUrl}',
        height: 100,
        width: 100,
      );
    }
    // Check if it's a local asset
    else if (imageUrl != null && imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _buildDefaultVehicleIcon(vehicle['name'], isSelected);
        },
      );
    }
    // Fallback to icon
    else {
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
        size: 50,
        color: isSelected ? AppColors.WHITE_COLOR : AppColors.PRIMARY_COLOR,
      ),
    );
  }

  // Updated fare details method
// Updated _buildFareDetails method with proper fare calculation
  Widget _buildFareDetails() {
    if (controller.selectedVehicleIndex.value < 0) {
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
    // Extract numeric part from distance string (e.g., "10.5 km" -> 10.5)
    String distanceStr = controller.distance.value.isNotEmpty
        ? controller.distance.value
        : '0 km';
    double actualDistanceKm =
        double.tryParse(distanceStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

    // Convert kilometers to miles (1 km = 0.621371 miles)
    double actualDistance = actualDistanceKm * 0.621371;

    // Extract numeric part from duration string (e.g., "25 mins" -> 25)
    String durationStr = controller.duration.value.isNotEmpty
        ? controller.duration.value
        : selectedVehicle['time'] ?? '0 mins';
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
        color: AppColors.GRAY.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.GRAY.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            'Total Estimated Fare',
            " \$${totalFare.toStringAsFixed(2)}",
            isPrice: true,
            isBold: true,
          ),

          const SizedBox(height: 8),

          // Trip Details - Show in miles
          _buildInfoRow(
            'Estimated Distance',
            '${actualDistance.toStringAsFixed(1)} miles',
          ),
          const SizedBox(height: 8),

          _buildInfoRow(
            'Estimated Time',
            durationStr,
          ),

          // Final note
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.PRIMARY_COLOR.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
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
        ],
      ),
    );
  }

// Updated _buildInfoRow method to handle bold text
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

  Widget _buildContinueButton() {
    return Obx(() {
      final isEnabled = controller.selectedVehicleIndex.value >= 0;
      final isLoading = controller.isVehicleLoading.value;

      return AppButton(
        buttonWidth: Get.width,
        buttonName: isLoading ? "Loading..." : "Continue",
        buttonColor: (isEnabled && !isLoading)
            ? AppColors.PRIMARY_COLOR
            : AppColors.GRAY.withOpacity(0.5),
        textColor: AppColors.WHITE_COLOR,
        buttonRadius: AppBorderRadius.BORDER_RADIUS_30,
        onTap: _handleContinue,
      );
    });
  }

  void _handleContinue() {
    if (controller.selectedVehicleIndex.value >= 0) {
      controller.proceedToBooking();
    } else {
      debugPrint('......................dgfdfg');
    }
  }

  @override
  void dispose() {
    mapController?.dispose();
    super.dispose();
  }
}
