import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
import 'package:truck_dropp/app_modules/address/model/user_address_model.dart';
import 'package:truck_dropp/data/data_sources/logged_in_user_data.dart';
import 'controller/map_controller.dart';

class DeliveryMap extends StatefulWidget {
  final bool isDropOff;
  final bool isEdit;
  final AddressClass? addressData;
  final double? initialLat;
  final double? initialLong;
  final Function(String address, double lat, double long) mapChanges;

  const DeliveryMap({
    Key? key,
    this.isDropOff = false,
    this.isEdit = false,
    this.initialLat,
    this.initialLong,
    required this.mapChanges,
    this.addressData,
  }) : super(key: key);

  @override
  State<DeliveryMap> createState() => _DeliveryMapState();
}

class _DeliveryMapState extends State<DeliveryMap> {
  final deliveryMapController = Get.put(DeliveryMapControllerController());
  GoogleMapController? _controller;

  String _mapStyle = '';
  CameraPosition? selectedCameraPosition;
  bool _isMapReady = false;
  bool _isInitialLocationSet = false;
  bool _isAnimating = false;
  bool _isProcessingCameraIdle = false;

  // ✅ NEW: Track if location was updated from parent (search selection)
  bool _isExternalUpdate = false;

  @override
  void initState() {
    super.initState();
    _loadMapStyle();
    _isInitialLocationSet = false;
  }

  @override
  void didUpdateWidget(DeliveryMap oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ✅ FIXED: Only update if coordinates actually changed AND are valid
    if (oldWidget.initialLat != widget.initialLat ||
        oldWidget.initialLong != widget.initialLong) {
      if (widget.initialLat != null &&
          widget.initialLong != null &&
          widget.initialLat != 0.0 &&
          widget.initialLong != 0.0) {
        print('🔄 didUpdateWidget triggered');
        print('📍 Old: ${oldWidget.initialLat}, ${oldWidget.initialLong}');
        print('📍 New: ${widget.initialLat}, ${widget.initialLong}');

        // Mark as external update (from search)
        _isExternalUpdate = true;
        _isInitialLocationSet = false;

        // Update map position
        _setInitialLocation();
      }
    }
  }

  void _loadMapStyle() async {
    try {
      _mapStyle = await rootBundle.loadString('assets/images/uber.json');
      if (mounted) setState(() {});
    } catch (e) {
      print('Error loading map style: $e');
    }
  }

  Future<bool> _checkLocationPermissions() async {
    try {
      PermissionStatus status = await Permission.location.status;
      if (status.isGranted) {
        return true;
      } else if (status.isPermanentlyDenied) {
        await openAppSettings();
        return false;
      } else {
        status = await Permission.location.request();
        return status.isGranted;
      }
    } catch (e) {
      print('Permission check error: $e');
      return false;
    }
  }

  Future<void> _setInitialLocation() async {
    if (_isInitialLocationSet || _controller == null || _isAnimating) return;

    _isAnimating = true;

    try {
      LatLng targetLocation;
      String address = '';

      // Priority 1: Use provided initial coordinates (from search or parent)
      if (widget.initialLat != null &&
          widget.initialLat != 0.0 &&
          widget.initialLong != null &&
          widget.initialLong != 0.0) {
        targetLocation = LatLng(widget.initialLat!, widget.initialLong!);
        print('📍 Using provided coordinates: $targetLocation');

        // Get address for these coordinates
        address = await deliveryMapController.getAddressFromLatLng(
            widget.initialLat!, widget.initialLong!);
      } else if (widget.isEdit && widget.addressData != null) {
        targetLocation =
            LatLng(widget.addressData!.latitude, widget.addressData!.longitude);
        address = widget.addressData!.completeAddress;
      } else if (await _checkLocationPermissions()) {
        // Only get current location if no coordinates provided
        Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);
        targetLocation = LatLng(position.latitude, position.longitude);

        address = await deliveryMapController.getAddressFromLatLng(
            position.latitude, position.longitude);
      } else {
        double lat =
            double.tryParse(LoggedInUserData.instance.latitude ?? '') ??
                31.5204;
        double lng =
            double.tryParse(LoggedInUserData.instance.longitude ?? '') ??
                74.3587;
        targetLocation = LatLng(lat, lng);
        address = LoggedInUserData.instance.address ?? '';
      }

      // Animate to target location
      CameraPosition cameraPosition = CameraPosition(
        target: targetLocation,
        zoom: 15.0,
      );

      await _controller!
          .animateCamera(CameraUpdate.newCameraPosition(cameraPosition));

      // Wait for animation to complete
      await Future.delayed(Duration(milliseconds: 800));

      // Update the callback with location data
      if (address.isNotEmpty) {
        widget.mapChanges(
            address, targetLocation.latitude, targetLocation.longitude);
        print('✅ Initial location set: $address');
      }

      _isInitialLocationSet = true;

      // ✅ Reset external update flag after animation completes
      await Future.delayed(Duration(milliseconds: 500));
      _isExternalUpdate = false;
    } catch (e) {
      print('Error setting initial location: $e');
      LatLng fallback = LatLng(31.5204, 74.3587);
      CameraPosition cameraPosition =
          CameraPosition(target: fallback, zoom: 15.0);
      await _controller
          ?.animateCamera(CameraUpdate.newCameraPosition(cameraPosition));
      widget.mapChanges('', fallback.latitude, fallback.longitude);
      _isInitialLocationSet = true;
      _isExternalUpdate = false;
    } finally {
      _isAnimating = false;
    }
  }

  Future<void> _moveToCurrentLocation() async {
    if (_controller == null || _isAnimating) return;

    _isAnimating = true;

    try {
      if (await _checkLocationPermissions()) {
        Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);

        LatLng currentLocation = LatLng(position.latitude, position.longitude);
        CameraPosition cameraPosition = CameraPosition(
          target: currentLocation,
          zoom: 15.0,
        );

        await _controller!
            .animateCamera(CameraUpdate.newCameraPosition(cameraPosition));

        // Wait for animation
        await Future.delayed(Duration(milliseconds: 800));

        // Get address for current location
        String address = await deliveryMapController.getAddressFromLatLng(
            position.latitude, position.longitude);

        if (address.isNotEmpty) {
          widget.mapChanges(address, position.latitude, position.longitude);
        }
      }
    } catch (e) {
      print('Error getting current location: $e');
      Get.snackbar('Error', 'Unable to get current location');
    } finally {
      _isAnimating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            zoomControlsEnabled: false,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomGesturesEnabled: true,
            mapToolbarEnabled: false,
            initialCameraPosition: CameraPosition(
              target: LatLng(
                widget.initialLat ?? 31.5204,
                widget.initialLong ?? 74.3587,
              ),
              zoom: 13.0,
            ),
            onMapCreated: (GoogleMapController controller) async {
              _controller = controller;

              if (_mapStyle.isNotEmpty) {
                try {
                  await controller.setMapStyle(_mapStyle);
                } catch (e) {
                  print('Error setting map style: $e');
                }
              }

              _isMapReady = true;
              await _setInitialLocation();
            },
            gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
              Factory<OneSequenceGestureRecognizer>(
                  () => EagerGestureRecognizer()),
              Factory<PanGestureRecognizer>(() => PanGestureRecognizer()),
              Factory<ScaleGestureRecognizer>(() => ScaleGestureRecognizer()),
              Factory<TapGestureRecognizer>(() => TapGestureRecognizer()),
              Factory<VerticalDragGestureRecognizer>(
                  () => VerticalDragGestureRecognizer()),
            },
            onCameraMove: (CameraPosition cameraPosition) {
              selectedCameraPosition = cameraPosition;
            },
            onCameraIdle: () async {
              // ✅ FIXED: Don't process if it's an external update (from search)
              if (_isAnimating ||
                  !_isMapReady ||
                  selectedCameraPosition == null ||
                  _isProcessingCameraIdle ||
                  _isExternalUpdate) {
                print(
                    '⏭️ Skipping onCameraIdle (external update or animating)');
                return;
              }

              _isProcessingCameraIdle = true;

              try {
                print(
                    '📍 Camera idle at: ${selectedCameraPosition!.target.latitude}, ${selectedCameraPosition!.target.longitude}');

                // Get address for the current camera position
                String address =
                    await deliveryMapController.getAddressFromLatLng(
                        selectedCameraPosition!.target.latitude,
                        selectedCameraPosition!.target.longitude);

                // Only update if address is not empty
                if (address.isNotEmpty) {
                  print('📍 Address fetched: $address');

                  // Update controller state
                  if (widget.isDropOff) {
                    deliveryMapController.updateDropOffLatLng(
                        selectedCameraPosition!.target.latitude.toString(),
                        selectedCameraPosition!.target.longitude.toString());
                    deliveryMapController.updateDropOffLocation(address);
                  } else {
                    deliveryMapController.updatePickupLatLng(
                        selectedCameraPosition!.target.latitude.toString(),
                        selectedCameraPosition!.target.longitude.toString());
                    deliveryMapController.updateLocation(address);
                  }

                  // Call the callback to update parent widget
                  widget.mapChanges(
                      address,
                      selectedCameraPosition!.target.latitude,
                      selectedCameraPosition!.target.longitude);

                  print('✅ Callback executed with address: $address');
                }
              } catch (e) {
                print('❌ Error in onCameraIdle: $e');
              } finally {
                _isProcessingCameraIdle = false;
              }
            },
          ),

          // Map pin in center
          Center(
            child: Image.asset(
              "assets/icons/mapPin.png",
              height: Get.height * 0.05,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.location_on,
                  size: Get.height * 0.04,
                  color: AppColors.PRIMARY_COLOR,
                );
              },
            ),
          ),

          // Current location button
          Positioned(
            bottom: 16,
            right: 16,
            child: InkWell(
              onTap: _moveToCurrentLocation,
              child: CircleAvatar(
                backgroundColor: AppColors.PRIMARY_COLOR,
                radius: 25,
                child: Icon(
                  Icons.location_searching_rounded,
                  color: AppColors.WHITE_COLOR,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
