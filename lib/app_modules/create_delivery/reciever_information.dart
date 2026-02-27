// ============================================
// FIXED: receiver_info_screen.dart
// ============================================

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:truck_dropp/app_modules/create_delivery/additional_information.dart';
import 'package:truck_dropp/app_modules/create_delivery/controller/create_delivery_controller.dart';
import 'package:truck_dropp/app_modules/create_delivery/select_vehicle_screen.dart';
import 'package:truck_dropp/app_modules/enable_location_screen/view/enter_pickup_location.dart';
import '../../../Utils/Loader/app_loader.dart';
import '../../../Utils/app_imports/app_imports.dart';
import '../../../utils/Widgets/map/delivery_map.dart';
import '../../../utils/Widgets/primary_app_bar.dart';
import '../enable_location_screen/controller/google_map_controller.dart';

class ReceiverInfoScreen extends StatefulWidget {
  const ReceiverInfoScreen({super.key});

  @override
  State<ReceiverInfoScreen> createState() => _ReceiverInfoScreenState();
}

class _ReceiverInfoScreenState extends State<ReceiverInfoScreen> {
  final deliveryController = Get.find<DeliveryController>();
  final locationController = Get.put(LocationController(), tag: 'receiver');

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  String phoneNumber = '';

  final ScrollController scrollController = ScrollController();
  bool isLoading = false;

  // ✅ NEW: Key to force map rebuild
  Key _mapKey = UniqueKey();

  // ✅ NEW: Flag to prevent map callback during search selection
  bool _isSelectingFromSearch = false;

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  void _loadExistingData() async {
    try {
      final receiverInfo = deliveryController.getReceiverInfo();
      if (receiverInfo != null) {
        nameController.text = receiverInfo.name;
        phoneController.text = receiverInfo.phoneNumber;
        phoneNumber = receiverInfo.phoneNumber;

        locationController.addressController.value.text =
            receiverInfo.address ?? '';

        if (receiverInfo.latitude != 0.0 && receiverInfo.longitude != 0.0) {
          locationController.updateLatLong(
              receiverInfo.latitude, receiverInfo.longitude);
          locationController.updateAddressLocation(receiverInfo.address ?? '');
        }
      } else {
        try {
          final livePosition = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high);
          locationController.updateLatLong(
              livePosition.latitude, livePosition.longitude);
        } catch (e) {
          locationController.updateLatLong(31.5204, 74.3587);
        }
      }
    } catch (e) {
      print('Error loading existing data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            CustomScrollView(
              controller: scrollController,
              slivers: [
                _buildMapSection(),
                SliverToBoxAdapter(
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      color: AppColors.WHITE_COLOR,
                      borderRadius: AppBorderRadius.BORDER_RADIUS_12,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 10),
                      child: _buildReceiverForm(),
                    ),
                  ),
                ),
                SliverPadding(padding: EdgeInsets.only(bottom: 20, top: 10)),
              ],
            ),
            _buildAppBar(),
            if (isLoading) _buildLoadingOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    return Obx(() {
      if (locationController.showSearch.value == true) {
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      }

      return SliverAppBar(
        pinned: false,
        expandedHeight: Get.height / 1.5,
        automaticallyImplyLeading: false,
        flexibleSpace: Stack(
          children: [
            FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: DeliveryMap(
                key: _mapKey, // ✅ Use key to force rebuild
                initialLat: locationController.lat.value == 0.0
                    ? null
                    : locationController.lat.value,
                initialLong: locationController.lang.value == 0.0
                    ? null
                    : locationController.lang.value,
                mapChanges: (String address, double lat, double long) {
                  // ✅ CRITICAL FIX: Ignore callback during search selection
                  if (_isSelectingFromSearch) {
                    print('⏭️ Ignoring map callback during search selection');
                    return;
                  }

                  print('📍 Map callback - Address: $address');
                  print('📍 Coordinates: $lat, $long');

                  // Update only if dragging map manually
                  locationController.updateLatLong(lat, long);
                  locationController.updateAddressLocation(address);

                  print(
                      '✅ Address updated: ${locationController.addressController.value.text}');
                },
              ),
            ),
            Positioned(
              bottom: -10,
              left: 0,
              right: 0,
              child: Container(
                height: 20,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAppBar() {
    return Positioned(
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
        centerText: 'Receiver Information',
        isImage: false,
        isDivider: false,
        isPrefix: true,
        isSuffix: false,
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black54,
      child: Center(
        child: CircularProgressIndicator(color: AppColors.PRIMARY_COLOR),
      ),
    );
  }

  Widget _buildReceiverForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.center,
          child: Container(
            height: 3,
            width: 50,
            decoration: BoxDecoration(
              color: AppColors.PRIMARY_COLOR,
              borderRadius: AppBorderRadius.BORDER_RADIUS_05,
            ),
          ),
        ),
        SizedBox(height: Get.height * 0.02),

        AppText(
          text: 'Receiver Information'.tr,
          fontWeight: FontWeight.w600,
          size: AppDimensions.FONT_SIZE_18,
        ),
        SizedBox(height: Get.height * 0.02),

        // Address Section
        AppText(
          text: 'Delivery Address'.tr,
          fontWeight: FontWeight.w500,
          size: AppDimensions.FONT_SIZE_16,
        ),
        SizedBox(height: Get.height * 0.01),

        _buildAddressSearchField(),
        _buildSearchResults(),
        SizedBox(height: Get.height * 0.02),

        // Name Section
        AppText(
          text: 'Receiver Name'.tr,
          fontWeight: FontWeight.w500,
          size: AppDimensions.FONT_SIZE_16,
        ),
        SizedBox(height: Get.height * 0.01),
        AppTextField(
          controller: nameController,
          hint: "Enter receiver's name".tr,
          borderRadius: AppBorderRadius.BORDER_RADIUS_10,
          maxLines: 1,
        ),
        SizedBox(height: Get.height * 0.02),

        // Phone Section
        _buildPhoneNumberField(),
        SizedBox(height: Get.height * 0.03),

        // Action Buttons
        Row(
          children: [
            Expanded(
              child: AppButton(
                buttonWidth: Get.width * 0.4,
                buttonName: "Back".tr,
                buttonColor: AppColors.WHITE_COLOR,
                textColor: AppColors.PRIMARY_COLOR,
                buttonRadius: AppBorderRadius.BORDER_RADIUS_30,
                onTap: _handleBack,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: AppButton(
                buttonWidth: Get.width * 0.4,
                buttonName: "Create Delivery".tr,
                buttonColor: AppColors.PRIMARY_COLOR,
                textColor: AppColors.WHITE_COLOR,
                buttonRadius: AppBorderRadius.BORDER_RADIUS_30,
                onTap: _handleCreateDelivery,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddressSearchField() {
    return Obx(() {
      final currentAddress = locationController.addressController.value.text;

      return AppTextField(
        key: ValueKey(currentAddress),
        borderRadius: AppBorderRadius.BORDER_RADIUS_05,
        hint: "Search delivery location".tr,
        onChanged: (val) {
          if (val != '') {
            locationController.updateStatus(true);
            locationController.updateLocationTile(true);
            locationController.findPlaces(placeName: val);
          } else {
            locationController.updateStatus(false);
            locationController.updateLocationTile(false);
          }
        },
        controller: locationController.addressController.value,
        isSuffix: true,
        suffixIcon: currentAddress.isEmpty
            ? const SizedBox.shrink()
            : InkWell(
                onTap: () {
                  locationController.addressController.value.clear();
                  locationController.updateStatus(false);
                  locationController.updateLocationTile(false);
                  if (mounted) setState(() {});
                },
                child: Icon(Icons.close, color: AppColors.GRAY),
              ),
      );
    });
  }

  Widget _buildSearchResults() {
    return Obx(() {
      if (!locationController.showSearch.value) {
        return const SizedBox.shrink();
      }

      return Container(
        constraints: BoxConstraints(
          maxHeight: Get.height * 0.4,
          minHeight: 0,
        ),
        decoration: BoxDecoration(
          color: AppColors.WHITE_COLOR,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.GRAY.withOpacity(0.3)),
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
                          await _selectLocation(i);
                        },
                        child: PredTile(
                          placePredictions:
                              locationController.placePredictionsList[i],
                          ontap: () async {
                            await _selectLocation(i);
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

  Future<void> _selectLocation(int index) async {
    print('\n🔍 ===== LOCATION SELECTION STARTED =====');

    // ✅ Set flag to prevent map callbacks
    _isSelectingFromSearch = true;

    FocusManager.instance.primaryFocus?.unfocus();
    locationController.updateLocationTile(false);

    try {
      final selectedPlace = locationController.placePredictionsList[index];
      print('📍 Selected place: ${selectedPlace.main_text}');

      // ✅ Get lat/long for selected place
      await locationController.getLatLongWithPlaceId(
        selectedPlace.place_id.toString(),
      );

      // ✅ Wait for coordinates to be updated
      await Future.delayed(Duration(milliseconds: 500));

      print(
          '📍 Updated coordinates: ${locationController.lat.value}, ${locationController.lang.value}');
      print(
          '📍 Updated address: ${locationController.addressController.value.text}');

      // ✅ Hide search results
      locationController.updateStatus(false);

      // ✅ Force rebuild map with new coordinates
      setState(() {
        _mapKey = UniqueKey(); // This forces DeliveryMap to rebuild
      });

      print('🗺️ Map rebuild triggered with new key');

      // ✅ Scroll to top to show map
      if (scrollController.hasClients) {
        await scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }

      // ✅ Wait for map to settle before re-enabling callbacks
      await Future.delayed(Duration(milliseconds: 1500));

      print('✅ Location selection completed');
      print('===== LOCATION SELECTION ENDED =====\n');
    } catch (e) {
      print('❌ Error selecting location: $e');
      appToastView(title: 'Failed to load location');
    } finally {
      // ✅ Re-enable map callbacks after everything settles
      _isSelectingFromSearch = false;
    }
  }

  Widget _buildPhoneNumberField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: 'Phone Number'.tr,
          fontWeight: FontWeight.w500,
          size: AppDimensions.FONT_SIZE_16,
        ),
        SizedBox(height: Get.height * 0.01),
        Localizations.override(
          context: context,
          locale: const Locale('en', 'US'),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.WHITE_COLOR,
              border: Border.all(color: AppColors.GRAY),
              borderRadius: AppBorderRadius.BORDER_RADIUS_05,
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 14.0),
              child: InternationalPhoneNumberInput(
                textStyle: TextStyle(color: AppColors.BLACK),
                cursorColor: AppColors.PRIMARY_COLOR,
                onInputChanged: (PhoneNumber number) {
                  phoneNumber = number.phoneNumber ?? '';
                },
                onInputValidated: (bool value) {
                  debugPrint('Phone validation: $value');
                },
                selectorTextStyle: const TextStyle(color: Colors.grey),
                selectorConfig: const SelectorConfig(
                  selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                ),
                initialValue: PhoneNumber(
                  isoCode: 'US',
                  phoneNumber: phoneController.text.isNotEmpty
                      ? phoneController.text
                      : null,
                ),
                ignoreBlank: false,
                autoValidateMode: AutovalidateMode.disabled,
                textFieldController: phoneController,
                formatInput: true,
                spaceBetweenSelectorAndTextField: 0,
                keyboardType: const TextInputType.numberWithOptions(),
                inputBorder: InputBorder.none,
                inputDecoration: InputDecoration(
                  hintText: 'Enter Phone Number'.tr,
                  hintStyle: const TextStyle(color: Colors.grey),
                  fillColor: Colors.white,
                  filled: true,
                  border: InputBorder.none,
                  isDense: true,
                ),
                onSaved: (PhoneNumber number) {
                  phoneNumber = number.phoneNumber ?? '';
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleBack() {
    if (_hasReceiverData()) {
      deliveryController.saveReceiverInfo(
        name: nameController.text,
        phoneNumber: phoneNumber,
        address: locationController.addressController.value.text,
        latitude: locationController.lat.value,
        longitude: locationController.lang.value,
      );
    }
    Get.back();
  }

  bool _hasReceiverData() {
    return nameController.text.isNotEmpty ||
        phoneController.text.isNotEmpty ||
        locationController.addressController.value.text.isNotEmpty;
  }

  Future<void> _handleCreateDelivery() async {
    if (_validateForm()) {
      setState(() {
        isLoading = true;
      });

      try {
        deliveryController.saveReceiverInfo(
          name: nameController.text,
          phoneNumber: phoneNumber,
          address: locationController.addressController.value.text,
          latitude: locationController.lat.value,
          longitude: locationController.lang.value,
        );

        await deliveryController.saveCompleteDelivery();

        Get.to(() => SelectVehicleScreen());
      } catch (e) {
        appToastView(title: 'Failed to create delivery');
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  bool _validateForm() {
    if (locationController.addressController.value.text.isEmpty) {
      appToastView(title: 'Please select delivery address');
      return false;
    }
    if (nameController.text.isEmpty) {
      appToastView(title: 'Please enter receiver name');
      return false;
    }
    if (phoneController.text.isEmpty) {
      appToastView(title: 'Please enter receiver phone number');
      return false;
    }

    // ✅ Phone number validation
    if (phoneNumber.isEmpty) {
      appToastView(title: 'Please enter a valid phone number');
      return false;
    }

    String digitsOnly = phoneNumber.replaceAll(RegExp(r'\D'), '');

    if (digitsOnly.length < 10) {
      appToastView(title: 'Phone number is not valid');
      return false;
    }

    if (digitsOnly.length > 15) {
      appToastView(title: 'Phone number is too long');
      return false;
    }

    return true;
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    scrollController.dispose();

    if (Get.isRegistered<LocationController>(tag: 'receiver')) {
      Get.delete<LocationController>(tag: 'receiver');
    }
    super.dispose();
  }
}
