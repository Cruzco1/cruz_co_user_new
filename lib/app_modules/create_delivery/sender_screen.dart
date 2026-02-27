// ============================================
// FIXED: sender_info_screen.dart
// ============================================

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:truck_dropp/app_modules/create_delivery/controller/create_delivery_controller.dart';
import 'package:truck_dropp/app_modules/create_delivery/reciever_information.dart';
import 'package:truck_dropp/app_modules/enable_location_screen/view/enter_pickup_location.dart';
import '../../../Utils/Loader/app_loader.dart';
import '../../../Utils/app_imports/app_imports.dart';
import '../../../utils/Widgets/map/delivery_map.dart';
import '../../../utils/Widgets/primary_app_bar.dart';
import '../enable_location_screen/controller/google_map_controller.dart';

class SenderInfoScreen extends StatefulWidget {
  const SenderInfoScreen({super.key});

  @override
  State<SenderInfoScreen> createState() => _SenderInfoScreenState();
}

class _SenderInfoScreenState extends State<SenderInfoScreen> {
  final deliveryController = Get.isRegistered()
      ? Get.find<DeliveryController>()
      : Get.put<DeliveryController>(DeliveryController());
  final locationController = Get.put(LocationController(), tag: 'sender');

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  String phoneNumber = '';
  bool saveDetails = false;

  final ScrollController scrollController = ScrollController();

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
    final senderInfo = deliveryController.getSenderInfo();
    if (senderInfo != null) {
      nameController.text = senderInfo.name;
      phoneController.text = senderInfo.phoneNumber;
      phoneNumber = senderInfo.phoneNumber;
      saveDetails = senderInfo.saveDetails;

      locationController.addressController.value.text = senderInfo.address;
      locationController.updateLatLong(
          senderInfo.latitude, senderInfo.longitude);
      locationController.updateAddressLocation(senderInfo.address);
    } else {
      try {
        final livePosition = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);

        locationController.updateLatLong(
            livePosition.latitude, livePosition.longitude);
      } catch (e) {
        debugPrint('Error getting current location: $e');
      }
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
                      child: _buildSenderForm(),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.only(bottom: 20, top: 10),
                ),
              ],
            ),
            _buildAppBar(),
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
        centerText: 'Sender Information',
        isImage: false,
        isDivider: false,
        isPrefix: true,
        isSuffix: false,
      ),
    );
  }

  Widget _buildSenderForm() {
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
        vSizedBox(),

        AppText(
          text: 'Sender Information'.tr,
          fontWeight: FontWeight.w600,
          size: AppDimensions.FONT_SIZE_18,
        ),
        SizedBox(height: Get.height * 0.02),

        // Address Section
        AppText(
          text: 'Pickup Address'.tr,
          fontWeight: FontWeight.w500,
          size: AppDimensions.FONT_SIZE_16,
        ),
        SizedBox(height: Get.height * 0.01),

        _buildAddressSearchField(),
        _buildSearchResults(),

        SizedBox(height: Get.height * 0.02),

        // Name Section
        AppText(
          text: 'Sender Name'.tr,
          fontWeight: FontWeight.w500,
          size: AppDimensions.FONT_SIZE_16,
        ),
        SizedBox(height: Get.height * 0.01),
        AppTextField(
          controller: nameController,
          hint: "Enter sender's name".tr,
          borderRadius: AppBorderRadius.BORDER_RADIUS_10,
          maxLines: 1,
        ),
        SizedBox(height: Get.height * 0.02),

        // Phone Section
        _buildPhoneNumberField(),

        SizedBox(height: Get.height * 0.02),

        SizedBox(height: Get.height * 0.03),
        AppButton(
          buttonWidth: Get.width,
          buttonName: "Continue to Receiver".tr,
          buttonColor: AppColors.PRIMARY_COLOR,
          textColor: AppColors.WHITE_COLOR,
          buttonRadius: AppBorderRadius.BORDER_RADIUS_30,
          onTap: _handleContinue,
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
        hint: "Search pickup location".tr,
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
                  phoneNumber = number.phoneNumber.toString();
                },
                onInputValidated: (bool value) {
                  debugPrint(value.toString());
                },
                selectorTextStyle: const TextStyle(color: Colors.grey),
                selectorConfig: const SelectorConfig(
                  selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                ),
                initialValue: PhoneNumber(
                  isoCode: 'US',
                  phoneNumber: phoneController.text,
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
                  debugPrint('On Saved: $number');
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleContinue() {
    if (_validateForm()) {
      deliveryController.saveSenderInfo(
        name: nameController.text,
        phoneNumber: phoneNumber,
        address: locationController.addressController.value.text,
        latitude: locationController.lat.value,
        longitude: locationController.lang.value,
        saveDetails: saveDetails,
      );

      Get.to(ReceiverInfoScreen());
    }
  }

  bool _validateForm() {
    if (locationController.addressController.value.text.isEmpty) {
      appToastView(title: 'Please select pickup address');
      return false;
    }
    if (nameController.text.isEmpty) {
      appToastView(title: 'Please enter sender name');
      return false;
    }
    if (phoneController.text.isEmpty) {
      appToastView(title: 'Please enter sender phone number');
      return false;
    }

    // ✅ Phone number validation
    if (phoneNumber.isEmpty) {
      appToastView(title: 'Please enter a valid phone number');
      return false;
    }

    // Remove all non-digit characters for length check
    String digitsOnly = phoneNumber.replaceAll(RegExp(r'\D'), '');

    // Check minimum length (at least 10 digits for most countries)
    if (digitsOnly.length < 10) {
      appToastView(title: 'Phone number is not valid');
      return false;
    }

    // Check maximum length (15 digits is international standard)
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

    if (Get.isRegistered<LocationController>(tag: 'sender')) {
      Get.delete<LocationController>(tag: 'sender');
    }

    super.dispose();
  }
}
