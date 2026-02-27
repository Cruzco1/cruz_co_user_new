// controller/delivery_route_controller.dart
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:http/http.dart' as http;
import 'dart:math' as math;
import 'package:truck_dropp/app_modules/create_delivery/controller/create_delivery_controller.dart';
import 'package:truck_dropp/app_modules/create_delivery/model/additional_information_model.dart';
import 'package:truck_dropp/app_modules/create_delivery/model/create_delivery_model.dart';
import 'package:truck_dropp/app_modules/order_success/order_success_screen.dart';
import 'package:truck_dropp/data/data_sources/remote/api_manager.dart';
import 'package:truck_dropp/utils/Themes/AppColors.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';
import '../../../utils/constants/app_constants.dart';
import '../additional_information.dart';
import '../model/vehicle_model.dart';

class DeliveryRouteController extends GetxController {
  late final DeliveryController deliveryController;

  // Observables
  final isLoading = true.obs;
  final isVehicleLoading = false.obs;
  final pickupLocation = Rxn<LatLng>();
  final deliveryLocation = Rxn<LatLng>();
  final markers = <Marker>[].obs;
  final polylines = <Polyline>[].obs;
  final distance = ''.obs;
  final duration = ''.obs;
  final selectedVehicleIndex = (-1).obs;

  // Vehicle related observables
  final vehicleList = <VehicleModel>[].obs;
  final vehicleOptions = <Map<String, dynamic>>[].obs;

  GoogleMapController? mapController;
  PolylinePoints polylinePoints = PolylinePoints();

  @override
  void onInit() {
    super.onInit();

    try {
      deliveryController = Get.find<DeliveryController>();
      debugPrint('Found existing DeliveryController instance');
    } catch (e) {
      debugPrint('DeliveryController not found, creating new instance: $e');
      deliveryController = Get.put(DeliveryController());
    }

    initializeRoute();
    // Wait for route initialization before loading vehicles
    Future.delayed(const Duration(milliseconds: 300), () {
      getVehiclesApi();
    });
  }

  void initializeRoute() async {
    try {
      isLoading.value = true;

      await Future.delayed(const Duration(milliseconds: 100));

      if (!deliveryController.validateDeliveryInfo()) {
        throw Exception(
            'Invalid delivery information. Please go back and check your details.');
      }

      final senderInfo = deliveryController.getSenderInfo();
      final receiverInfo = deliveryController.getReceiverInfo();

      debugPrint('Sender Info: ${senderInfo?.toJson()}');
      debugPrint('Receiver Info: ${receiverInfo?.toJson()}');

      if (senderInfo != null && receiverInfo != null) {
        if (senderInfo.latitude == 0.0 ||
            senderInfo.longitude == 0.0 ||
            receiverInfo.latitude == 0.0 ||
            receiverInfo.longitude == 0.0) {
          throw Exception(
              'Invalid coordinates provided. Please check your addresses.');
        }

        pickupLocation.value =
            LatLng(senderInfo.latitude, senderInfo.longitude);
        deliveryLocation.value =
            LatLng(receiverInfo.latitude, receiverInfo.longitude);

        debugPrint('Pickup Location: ${pickupLocation.value}');
        debugPrint('Delivery Location: ${deliveryLocation.value}');

        await _createMarkers(senderInfo, receiverInfo);
        await _getRouteAndCreatePolyline();
        _calculateDistanceAndDuration();

        await Future.delayed(const Duration(milliseconds: 500));
        _fitCameraToMarkers();
      } else {
        throw Exception(
            'Sender or receiver information is missing. Please go back and complete all required fields. Sender: ${senderInfo != null}, Receiver: ${receiverInfo != null}');
      }
    } catch (e) {
      debugPrint('Error initializing route: $e');
      // Get.snackbar(
      //   'Error',
      //   'Failed to initialize route: ${e.toString()}',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getVehiclesApi() async {
    try {
      isVehicleLoading.value = true;
      vehicleOptions.clear(); // Clear previous data
      debugPrint('Fetching vehicles from API...');

      var response = await ApiManager()
          .requestAPi(ApiConstant.vehcleList, method: APIMethod.get);

      debugPrint('Response received: $response');
      debugPrint('Response type: ${response.runtimeType}');

      Map<String, dynamic> jsonData;

      // Handle different response types
      if (response is String) {
        jsonData = jsonDecode(response);
      } else if (response is Map<String, dynamic>) {
        jsonData = response;
      } else {
        jsonData = jsonDecode(response.toString());
      }

      debugPrint('Parsed JSON: $jsonData');

      // Check for successful response
      if (jsonData['status_code'] == 200 || jsonData['status'] == true) {
        debugPrint('Data field: ${jsonData['data']}');

        // Ensure data is not null
        if (jsonData['data'] != null) {
          final vehicleResponse = VehicleResponse.fromJson(jsonData);
          vehicleList.value = vehicleResponse.data ?? [];

          debugPrint('Vehicle list loaded: ${vehicleList.length} vehicles');

          if (vehicleList.isNotEmpty) {
            await _convertToVehicleOptions();
            debugPrint('Vehicle options created: ${vehicleOptions.length}');
          } else {
            debugPrint('No vehicles in response');
            // Get.snackbar(
            //   'Info',
            //   'No vehicles available at the moment',
            //   snackPosition: SnackPosition.BOTTOM,
            // );
          }
        } else {
          debugPrint('Data field is null');
          // Get.snackbar(
          //   'Error',
          //   'No vehicle data received',
          //   snackPosition: SnackPosition.BOTTOM,
          // );
        }
      } else {
        String errorMessage = jsonData['message'] ?? 'Failed to load vehicles';
        debugPrint('API Error: $errorMessage');
        // Get.snackbar(
        //   'Error',
        //   errorMessage,
        //   snackPosition: SnackPosition.BOTTOM,
        // );
      }
    } catch (e, stackTrace) {
      debugPrint('Error fetching vehicles: $e');
      debugPrint('Stack trace: $stackTrace');
      // Get.snackbar(
      //   'Error',
      //   'Failed to load vehicles. Please try again.',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
    } finally {
      isVehicleLoading.value = false;
    }
  }

  Future<void> _convertToVehicleOptions() async {
    try {
      List<Map<String, dynamic>> options = [];

      for (var vehicle in vehicleList) {
        debugPrint('Processing vehicle: ${vehicle.name}');

        String estimatedTime =
            _calculateEstimatedTime(vehicle.name ?? 'Unknown');

        Map<String, dynamic> option = vehicle.toVehicleOption(
          estimatedTime: estimatedTime,
        );

        // Calculate fare if distance is available
        if (distance.value.isNotEmpty && vehicle.fare != null) {
          double distanceInKm = _extractDistanceInKm();
          double calculatedFare =
              _calculateDynamicFare(vehicle.fare!, distanceInKm);
          option['price'] = calculatedFare.toStringAsFixed(0);
          debugPrint('Calculated fare for ${vehicle.name}: $calculatedFare');
        } else {
          // Use base fare if distance not available
          option['price'] = vehicle.fare?.baseFare.toStringAsFixed(0) ?? '0';
        }

        options.add(option);
      }

      vehicleOptions.value = options;
      debugPrint(
          'Vehicle options updated successfully: ${vehicleOptions.length} options');

      // Trigger UI update
      vehicleOptions.refresh();
    } catch (e, stackTrace) {
      debugPrint('Error converting vehicle options: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  String _calculateEstimatedTime(String vehicleName) {
    String baseTime = duration.value.isNotEmpty ? duration.value : '20 mins';

    switch (vehicleName.toLowerCase()) {
      case 'car':
        return baseTime;
      case 'midsize':
        return _addMinutes(baseTime, 5);
      case 'truck':
      case 'box truck':
        return _addMinutes(baseTime, 10);
      default:
        return baseTime;
    }
  }

  String _addMinutes(String timeString, int additionalMinutes) {
    try {
      RegExp regExp = RegExp(r'(\d+)\s*min');
      Match? match = regExp.firstMatch(timeString);

      if (match != null) {
        int currentMinutes = int.parse(match.group(1)!);
        int totalMinutes = currentMinutes + additionalMinutes;

        if (totalMinutes < 60) {
          return '$totalMinutes mins';
        } else {
          int hours = totalMinutes ~/ 60;
          int remainingMinutes = totalMinutes % 60;
          return '${hours}h ${remainingMinutes}m';
        }
      }
    } catch (e) {
      debugPrint('Error adding minutes: $e');
    }

    return timeString;
  }

  double _extractDistanceInKm() {
    try {
      String distanceStr =
          distance.value.replaceAll(' km', '').replaceAll(',', '');
      return double.parse(distanceStr);
    } catch (e) {
      debugPrint('Error extracting distance: $e');
      return 10.0;
    }
  }

  double _calculateDynamicFare(VehicleFare fare, double distanceInKm) {
    try {
      double estimatedTimeInMinutes = _extractTimeInMinutes();

      double calculatedFare = fare.baseFare +
          (distanceInKm * fare.distanceUnit) +
          (estimatedTimeInMinutes * fare.timeUnit);

      return math.max(calculatedFare, fare.baseFare);
    } catch (e) {
      debugPrint('Error calculating dynamic fare: $e');
      return fare.baseFare;
    }
  }

// Add this helper method if not present
  double _extractTimeInMinutes() {
    try {
      RegExp regExp = RegExp(r'(\d+)\s*min');
      Match? match = regExp.firstMatch(duration.value);
      if (match != null) {
        return double.parse(match.group(1)!);
      }
    } catch (e) {
      debugPrint('Error extracting time: $e');
    }
    return 20.0; // Default value
  }

  var isOrderLoading = false.obs;
  Future<Map<String, dynamic>?> placeOrder({
    required PackageInformation additionalInformation,
    required String total,
    required String subtotal,
    required String serviceFee,
  }) async {
    try {
      isOrderLoading.value = true;

      final senderInfo = deliveryController.getSenderInfo();
      final receiverInfo = deliveryController.getReceiverInfo();
      final selectedVehicle = getSelectedVehicle();

      if (senderInfo == null ||
          receiverInfo == null ||
          selectedVehicle == null) {
        debugPrint('Error: Missing required information');
        throw Exception('Missing sender, receiver, or vehicle information');
      }

      List<dio.MultipartFile> imageFiles = [];
      if (additionalInformation.images.isNotEmpty) {
        for (String imagePath in additionalInformation.images) {
          try {
            final file = await dio.MultipartFile.fromFile(imagePath);
            imageFiles.add(file);
            debugPrint('Added image: $imagePath');
          } catch (e) {
            debugPrint('Failed to add image $imagePath: $e');
          }
        }
      }

      dio.FormData formData = dio.FormData.fromMap({
        'pickup_address': senderInfo.address,
        'pickup_lat': senderInfo.latitude.toString(),
        'pickup_long': senderInfo.longitude.toString(),
        'pickup_personal': senderInfo.name.toString(),
        'pickup_contact_phone': senderInfo.phoneNumber,
        'delivery_address': receiverInfo.address,
        'delivery_lat': receiverInfo.latitude.toString(),
        'delivery_long': receiverInfo.longitude.toString(),
        'delivery_personal': receiverInfo.name.toString(),
        'delivery_contact_phone': receiverInfo.phoneNumber,
        'instruction': additionalInformation.additionalNotes ?? '',
        'service_fee': serviceFee,
        'total': total,
        'vehicle_id': selectedVehicle['id']?.toString() ?? '',
        'transaction_id': '',
        'card_id': paymentController.selectedCard.value?.id.toString() ?? '',
        'category_id': additionalInformation.parcelType,
        'weight': additionalInformation.weight.toString(),
        'qty': additionalInformation.quantity.toString(),
        'sub_total': subtotal,
        'order_image[]': imageFiles
      });
      debugPrint('....................form data response $formData');
      final response = await ApiManager().requestAPi(
          ApiConstant.place_order_url,
          multiPartData: formData,
          isMultiPart: true);

      debugPrint('Raw API Response: $response');
      debugPrint('Response Type: ${response.runtimeType}');

      Map<String, dynamic>? responseMap;

      if (response == null) {
        throw Exception('No response received from server');
      }

      if (response is Map<String, dynamic>) {
        responseMap = response;
      } else if (response is String) {
        try {
          responseMap = jsonDecode(response) as Map<String, dynamic>;
        } catch (e) {
          debugPrint('Failed to parse JSON string: $e');
          throw Exception('Invalid JSON response format');
        }
      } else {
        try {
          final responseString = response.toString();
          responseMap = jsonDecode(responseString) as Map<String, dynamic>;
        } catch (e) {
          debugPrint('Failed to parse response: $e');
          debugPrint('Response content: $response');
          throw Exception(
              'Invalid response format: Expected Map but got ${response.runtimeType}');
        }
      }

      if (responseMap == null) {
        throw Exception('Failed to parse response into Map format');
      }

      final statusCode = responseMap['status_code'];
      debugPrint('Status Code: $statusCode');

      if (statusCode == 200) {
        debugPrint('Order placed successfully: ${responseMap['message']}');

        final data = responseMap['data'] as Map<String, dynamic>?;

        if (data != null) {
          _clearOrderData();

          Get.to(() => OrderSuccessScreen(), arguments: {
            'orderId': data['id']?.toString() ?? '',
            'orderNumber': data['id']?.toString() ?? '',
            'price': total.toString(),
            'transactionId': data['transaction_id']?.toString() ?? '',
            'status': data['status']?.toString() ?? 'pending',
          });
          return responseMap;
        } else {
          debugPrint(
              'Warning: No data received in response, but order was successful');
          _clearOrderData();
          Get.to(() => OrderSuccessScreen(), arguments: {
            'orderId': data?['id']?.toString() ?? '',
            'orderNumber': data?['id']?.toString() ?? '',
            'price': total.toString(),
            'transactionId': data?['transaction_id']?.toString() ?? '',
            'status': data?['status']?.toString() ?? 'pending',
          });
          return responseMap;
        }
      } else {
        final message = responseMap['message'] ?? 'Unknown error occurred';
        debugPrint('API Error: $message');
        throw Exception('API Error: $message');
      }
    } catch (e) {
      debugPrint("Error in placeOrder: $e");

      if (e is dio.DioException) {
        debugPrint("Network error: ${e.message}");
        debugPrint("Response data: ${e.response?.data}");
        throw Exception('Network error: Please check your connection');
      } else {
        rethrow;
      }
    } finally {
      isOrderLoading.value = false;
    }
  }

  void _clearOrderData() {
    try {
      paymentController.selectedCard.value = null;
      debugPrint('All order data cleared successfully');
    } catch (e) {
      debugPrint('Error clearing order data: $e');
    }
  }

  void _clearOrderDataAlternative() {
    paymentController.selectedCard.value = null;
    debugPrint('Order data cleared after successful order');
  }

  bool validateOrderData({
    required PackageInformation additionalInformation,
    required String total,
  }) {
    final senderInfo = deliveryController.getSenderInfo();
    final receiverInfo = deliveryController.getReceiverInfo();
    final selectedVehicle = getSelectedVehicle();

    if (senderInfo == null) {
      debugPrint('Validation Error: Sender information is missing');
      return false;
    }

    if (receiverInfo == null) {
      debugPrint('Validation Error: Receiver information is missing');
      return false;
    }

    if (selectedVehicle == null) {
      debugPrint('Validation Error: Vehicle selection is missing');
      return false;
    }

    if (total.isEmpty) {
      debugPrint('Validation Error: Total amount is missing');
      return false;
    }

    if (additionalInformation.parcelType.isEmpty ?? true) {
      debugPrint('Validation Error: Parcel type is missing');
      return false;
    }

    return true;
  }

  // double _extractTimeInMinutes() {
  //   try {
  //     String timeStr = duration.value;

  //     if (timeStr.contains('h')) {
  //       RegExp hourRegExp = RegExp(r'(\d+)h');
  //       RegExp minuteRegExp = RegExp(r'(\d+)m');

  //       int hours = 0;
  //       int minutes = 0;

  //       Match? hourMatch = hourRegExp.firstMatch(timeStr);
  //       Match? minuteMatch = minuteRegExp.firstMatch(timeStr);

  //       if (hourMatch != null) {
  //         hours = int.parse(hourMatch.group(1)!);
  //       }
  //       if (minuteMatch != null) {
  //         minutes = int.parse(minuteMatch.group(1)!);
  //       }

  //       return (hours * 60 + minutes).toDouble();
  //     } else {
  //       RegExp regExp = RegExp(r'(\d+)\s*min');
  //       Match? match = regExp.firstMatch(timeStr);

  //       if (match != null) {
  //         return double.parse(match.group(1)!);
  //       }
  //     }
  //   } catch (e) {
  //     debugPrint('Error extracting time in minutes: $e');
  //   }

  //   return 20.0;
  // }

  // UPDATED METHOD: Create markers with asset images
  Future<void> _createMarkers(senderInfo, receiverInfo) async {
    try {
      markers.clear();

      // Create default markers first for immediate display
      markers.addAll([
        Marker(
          markerId: const MarkerId('pickup'),
          position: pickupLocation.value!,
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: InfoWindow(
            title: 'Pickup Location',
            snippet: senderInfo.address,
          ),
        ),
        Marker(
          markerId: const MarkerId('delivery'),
          position: deliveryLocation.value!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: 'Delivery Location',
            snippet: receiverInfo.address,
          ),
        ),
      ]);

      // Try to load custom markers from assets
      try {
        final pickupIcon = await _getMarkerIconFromAsset(
          "assets/current.png", // Your pickup marker image path
          width: 100, // Adjust size as needed
        );

        final deliveryIcon = await _getMarkerIconFromAsset(
          'assets/destination.png', // Your delivery marker image path
          width: 100, // Adjust size as needed
        );

        // Update markers with asset images
        markers.clear();
        markers.addAll([
          Marker(
            markerId: const MarkerId('pickup'),
            position: pickupLocation.value!,
            icon: pickupIcon,
            infoWindow: InfoWindow(
              title: 'Pickup Location',
              snippet: senderInfo.address,
            ),
          ),
          Marker(
            markerId: const MarkerId('delivery'),
            position: deliveryLocation.value!,
            icon: deliveryIcon,
            infoWindow: InfoWindow(
              title: 'Delivery Location',
              snippet: receiverInfo.address,
            ),
          ),
        ]);

        debugPrint('Custom asset markers loaded successfully');
      } catch (assetError) {
        debugPrint(
            'Asset marker loading failed, using default markers: $assetError');
      }
    } catch (e) {
      debugPrint('Error creating markers: $e');
    }
  }

  // NEW METHOD: Load marker icon from assets
  Future<BitmapDescriptor> _getMarkerIconFromAsset(
    String assetPath, {
    int width = 100,
  }) async {
    try {
      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();

      // Decode image
      final ui.Codec codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: width,
      );

      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image image = frameInfo.image;

      // Convert to bytes
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        throw Exception('Failed to convert image to bytes');
      }

      final Uint8List resizedBytes = byteData.buffer.asUint8List();

      return BitmapDescriptor.fromBytes(resizedBytes);
    } catch (e) {
      debugPrint('Error loading marker from asset: $e');
      // Return default marker as fallback
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
  }

  Future<void> _getRouteAndCreatePolyline() async {
    try {
      if (pickupLocation.value == null || deliveryLocation.value == null) {
        debugPrint('Pickup or delivery location is null');
        return;
      }

      debugPrint(
          'Getting route between ${pickupLocation.value} and ${deliveryLocation.value}');

      polylines.clear();

      if (AppConstants.googleApiKey.isEmpty) {
        debugPrint('Google API key is empty, creating direct polyline');
        _createDirectPolyline();
        return;
      }

      try {
        PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
          googleApiKey: AppConstants.googleApiKey,
          request: PolylineRequest(
            origin: PointLatLng(
              pickupLocation.value!.latitude,
              pickupLocation.value!.longitude,
            ),
            destination: PointLatLng(
              deliveryLocation.value!.latitude,
              deliveryLocation.value!.longitude,
            ),
            mode: TravelMode.driving,
          ),
        );

        debugPrint('Polyline result status: ${result.status}');
        debugPrint('Polyline points count: ${result.points.length}');

        List<LatLng> polylineCoordinates = [];

        if (result.points.isNotEmpty && result.status == 'OK') {
          for (var point in result.points) {
            polylineCoordinates.add(LatLng(point.latitude, point.longitude));
          }

          polylines.add(
            Polyline(
              polylineId: const PolylineId('route'),
              points: polylineCoordinates,
              color: AppColors.PRIMARY_COLOR,
              width: 4,
              patterns: [],
              startCap: Cap.roundCap,
              endCap: Cap.roundCap,
            ),
          );
          debugPrint(
              'Polyline created with ${polylineCoordinates.length} points');
        } else {
          debugPrint('API failed or no points, creating direct polyline');
          _createDirectPolyline();
        }
      } catch (apiError) {
        debugPrint('Google Directions API error: $apiError');
        _createDirectPolyline();
      }
    } catch (e) {
      debugPrint('Error in _getRouteAndCreatePolyline: $e');
      _createDirectPolyline();
    }
  }

  void _createDirectPolyline() {
    if (pickupLocation.value == null || deliveryLocation.value == null) return;

    polylines.clear();
    polylines.add(
      Polyline(
        polylineId: const PolylineId('direct_route'),
        points: [pickupLocation.value!, deliveryLocation.value!],
        color: AppColors.PRIMARY_COLOR,
        width: 4,
        patterns: [PatternItem.dash(20), PatternItem.gap(20)],
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
      ),
    );
    debugPrint('Direct polyline created');
  }

  void _calculateDistanceAndDuration() {
    try {
      if (pickupLocation.value == null || deliveryLocation.value == null) {
        distance.value = 'Unknown';
        duration.value = 'Unknown';
        return;
      }

      double distanceInKm = _calculateDistance(
        pickupLocation.value!.latitude,
        pickupLocation.value!.longitude,
        deliveryLocation.value!.latitude,
        deliveryLocation.value!.longitude,
      );

      distance.value = '${distanceInKm.toStringAsFixed(1)} km';

      double estimatedHours = distanceInKm / 40;
      int estimatedMinutes = (estimatedHours * 60).round();

      if (estimatedMinutes < 10) estimatedMinutes = 10;

      if (estimatedMinutes < 60) {
        duration.value = '$estimatedMinutes mins';
      } else {
        int hours = estimatedMinutes ~/ 60;
        int remainingMinutes = estimatedMinutes % 60;
        duration.value = '${hours}h ${remainingMinutes}m';
      }

      debugPrint('Distance: ${distance.value}, Duration: ${duration.value}');

      if (vehicleList.isNotEmpty) {
        _convertToVehicleOptions();
      }
    } catch (e) {
      debugPrint('Error calculating distance: $e');
      distance.value = 'Unknown';
      duration.value = 'Unknown';
    }
  }

  double _calculateDistance(
      double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371;

    double dLat = _degreesToRadians(lat2 - lat1);
    double dLng = _degreesToRadians(lng2 - lng1);

    double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);

    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  void _fitCameraToMarkers() {
    try {
      if (mapController == null ||
          pickupLocation.value == null ||
          deliveryLocation.value == null) {
        debugPrint('Cannot fit camera: missing controller or locations');
        return;
      }

      double minLat = math.min(
          pickupLocation.value!.latitude, deliveryLocation.value!.latitude);
      double maxLat = math.max(
          pickupLocation.value!.latitude, deliveryLocation.value!.latitude);
      double minLng = math.min(
          pickupLocation.value!.longitude, deliveryLocation.value!.longitude);
      double maxLng = math.max(
          pickupLocation.value!.longitude, deliveryLocation.value!.longitude);

      double latPadding = math.max((maxLat - minLat) * 0.2, 0.005);
      double lngPadding = math.max((maxLng - minLng) * 0.2, 0.005);

      LatLngBounds bounds = LatLngBounds(
        southwest: LatLng(minLat - latPadding, minLng - lngPadding),
        northeast: LatLng(maxLat + latPadding, maxLng + lngPadding),
      );

      mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100.0),
      );

      debugPrint('Camera fitted to bounds: $bounds');
    } catch (e) {
      debugPrint('Error fitting camera to markers: $e');

      if (pickupLocation.value != null) {
        mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(pickupLocation.value!, 12),
        );
      }
    }
  }

  void setMapController(GoogleMapController controller) {
    mapController = controller;
    Future.delayed(const Duration(milliseconds: 1000), () {
      _fitCameraToMarkers();
    });
  }

  void selectVehicle(int index) {
    selectedVehicleIndex.value = index;
  }

  Map<String, dynamic>? getSelectedVehicle() {
    if (selectedVehicleIndex.value >= 0 &&
        selectedVehicleIndex.value < vehicleOptions.length) {
      return vehicleOptions[selectedVehicleIndex.value];
    }
    return null;
  }

  VehicleModel? getSelectedVehicleModel() {
    if (selectedVehicleIndex.value >= 0 &&
        selectedVehicleIndex.value < vehicleList.length) {
      return vehicleList[selectedVehicleIndex.value];
    }
    return null;
  }

  void proceedToBooking() {
    if (selectedVehicleIndex.value >= 0) {
      final selectedVehicle = getSelectedVehicle();
      final selectedVehicleModel = getSelectedVehicleModel();

      debugPrint('Selected vehicle: $selectedVehicle');
      debugPrint('Selected vehicle model: ${selectedVehicleModel?.name}');
      debugPrint('Sender info: ${deliveryController.senderInfo}');
      debugPrint('Receiver info: ${deliveryController.receiverInfo}');

      Get.to(
        () => CourierInformationScreen(
          title: 'Additional Information',
          description: 'Upload receipt or photos',
        ),
      );
    }
  }

  void calculateRouteUsingGoogleMaps(
      {required String pickup, required String destination}) async {
    try {
      isVehicleLoading.value = true;
      distance.value = '';
      duration.value = '';

      String apiKey = AppConstants.googleApiKey;
      String url = 'https://maps.googleapis.com/maps/api/distancematrix/json?'
          'origins=${Uri.encodeComponent(pickup)}&'
          'destinations=${Uri.encodeComponent(destination)}&'
          'mode=driving&'
          'units=metric&'
          'key=$apiKey';

      var response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        if (data['status'] == 'OK' && data['rows'].isNotEmpty) {
          var element = data['rows'][0]['elements'][0];

          if (element['status'] == 'OK') {
            distance.value = element['distance']['text'] ?? '0 km';
            duration.value = element['duration']['text'] ?? '0 mins';

            print(
                'Route calculated via Google Maps - Distance: ${distance.value}, Duration: ${duration.value}');
          } else {
            throw Exception('Route not found');
          }
        } else {
          throw Exception('Invalid API response');
        }
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error calculating route with Google Maps: $e');

      distance.value = '12.8 km';
      duration.value = '22 mins';

      // Get.snackbar(
      //   'Error',
      //   'Failed to calculate route. Using estimated values.',
      //   backgroundColor: Colors.orange,
      //   colorText: Colors.white,
      // );
    } finally {
      isVehicleLoading.value = false;
    }
  }

  double _calculateStraightLineDistance(
      double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371;

    double dLat = _degreesToRadians(lat2 - lat1);
    double dLng = _degreesToRadians(lng2 - lng1);

    double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);

    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    double distance = earthRadius * c;

    return distance;
  }

  @override
  void onClose() {
    mapController?.dispose();
    super.onClose();
  }
}
