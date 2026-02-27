import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
// import 'package:truck_dropp/app_modules/dashboard/view/order_screen/Model/order_detail_model.dart';
import 'package:truck_dropp/data/data_sources/logged_in_user_data.dart';

import '../../../../../Utils/app_imports/app_imports.dart';
import '../../../../../data/data_sources/remote/api_manager.dart';
import '../../../../../utils/constants/app_constants.dart';
// import '../Model/delivery_order_model.dart';
import '../model/order_detail_model.dart';

class OrderDetailsController extends GetxController {
  // Map controller and styling
  GoogleMapController? _mapController;
  String _mapStyle = '';

  // Polyline management
  final Set<Polyline> _polylines = <Polyline>{};
  final Set<Marker> _markers = <Marker>{};
  final PolylinePoints _polylinePoints = PolylinePoints();

  // Observables
  final RxBool isLoading = false.obs;
  final RxBool isPolylineLoading = false.obs;
  final Rxn<OrderDetail> orderDetails = Rxn<OrderDetail>();
  // final RxList<DeliveryOrderData> packagesOrders = <DeliveryOrderData>[].obs;
  final RxDouble totalDistance = 0.0.obs;
  final RxString estimatedTime = ''.obs;

  // Constants
  static const int _polylineWidth = 4;
  static const double _defaultZoom = 14.0;
  static const double _mapBoundsPadding = 100.0;
  static const int _maxRetries = 3;

  // Getters
  Set<Polyline> get polylines => _polylines;
  Set<Marker> get markers => _markers;
  GoogleMapController? get mapController => _mapController;

  @override
  void onInit() {
    super.onInit();
    _loadMapStyle();
  }

  @override
  void onClose() {
    _mapController?.dispose();
    super.onClose();
  }

  /// Initialize controller data
  Future<void> initializeData(BuildContext context) async {
    try {
      final arguments = Get.arguments as Map<String, dynamic>? ?? {};
      await getFoodOrderDetails(
        context,
        // restId: arguments['restId']?.toString() ?? '',
        orderNumber: arguments['orderNumber']?.toString() ?? '',
      );
    } catch (e) {
      debugPrint('Error initializing data: $e');
      _showErrorToast('Failed to initialize order details');
    }
  }

  /// Load map style from assets
  Future<void> _loadMapStyle() async {
    try {
      _mapStyle = await rootBundle.loadString('assets/images/uber.json');
      debugPrint('Map style loaded successfully');
    } catch (e) {
      debugPrint('Error loading map style: $e');
    }
  }

  /// Set map controller when map is ready
  void onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (_mapStyle.isNotEmpty) {
      _mapController?.setMapStyle(_mapStyle);
    }
  }

  /// Re-order functionality
  Future<void> reOrder({required String orderId}) async {
    if (orderId.isEmpty) {
      _showErrorToast('Order ID is required');
      return;
    }

    debugPrint('Re-ordering: $orderId');
    isLoading.value = true;

    try {
      final response = await ApiManager().requestAPi(
        ApiConstant.re_order_url,
        data: {'order_id': orderId},
      );

      final jsonData = jsonDecode(response.toString());

      if (jsonData['status'] == 200) {
        _showSuccessToast(
            jsonData['message']?.toString() ?? 'Order placed successfully');
        Get.back(result: true);
      } else {
        _showErrorToast(
            jsonData['message']?.toString() ?? 'Failed to place order');
      }
    } catch (e) {
      debugPrint('Re-order error: $e');
      _showErrorToast('Network error occurred');
    } finally {
      isLoading.value = false;
    }
  }

  /// Professional polyline drawing with retry mechanism and distance calculation
  Future<void> drawPolyline({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
    int retryCount = 0,
  }) async {
    if (!_validateCoordinates(
        originLat, originLng, destinationLat, destinationLng)) {
      _showErrorToast('Invalid coordinates provided');
      return;
    }

    debugPrint(
        'Drawing polyline from ($originLat, $originLng) to ($destinationLat, $destinationLng)');

    // Check if distance is very large (> 1000km) and warn user
    final straightLineDistance = _calculateDistanceBetweenPoints(
        originLat, originLng, destinationLat, destinationLng);

    if (straightLineDistance > 1000) {
      debugPrint(
          'Warning: Very long distance detected (${straightLineDistance.toStringAsFixed(1)} km)');
      _showInfoToast(
          'Drawing route for very long distance, this may take a moment...');
    }

    if (!(await _checkLocationPermissions())) {
      _showErrorToast('Location permission required');
      return;
    }

    isPolylineLoading.value = true;

    try {
      // Clear existing polylines and markers
      _clearMapData();

      // Get polyline points with enhanced fallback strategies
      final polylineCoordinates = await _getPolylineCoordinates(
          originLat, originLng, destinationLat, destinationLng, retryCount);

      if (polylineCoordinates.isEmpty) {
        throw Exception('Unable to create route between the locations');
      }

      // Create polyline with different styling for fallback routes
      await _createPolyline(polylineCoordinates,
          isFallback: polylineCoordinates.length <= 11);

      // Create markers
      await _createMarkers(
          originLat, originLng, destinationLat, destinationLng);

      // Calculate distance and estimated time
      _calculateRouteMetrics(polylineCoordinates);

      // Fit map to show entire route
      _fitMapToRoute();

      update();
      debugPrint(
          'Polyline drawn successfully with ${polylineCoordinates.length} points');

      // Show success message for very long distances
      if (straightLineDistance > 500) {
        _showSuccessToast(
            'Route displayed for ${straightLineDistance.toStringAsFixed(0)} km distance');
      }
    } catch (e) {
      debugPrint('Error drawing polyline: $e');

      // Check if it's a ZERO_RESULTS error and we haven't exceeded max retries
      if (e.toString().contains('ZERO_RESULTS') && retryCount < _maxRetries) {
        debugPrint('Retrying polyline drawing (attempt ${retryCount + 1})');

        // Exponential backoff with jitter
        final delay = Duration(
            seconds:
                (math.pow(2, retryCount).toInt() + math.Random().nextInt(3)));
        await Future.delayed(delay);

        return drawPolyline(
          originLat: originLat,
          originLng: originLng,
          destinationLat: destinationLat,
          destinationLng: destinationLng,
          retryCount: retryCount + 1,
        );
      } else {
        // Final fallback: create straight line route
        debugPrint('All retries failed, creating emergency fallback route');
        try {
          final fallbackRoute = _createStraightLineRoute(
              originLat, originLng, destinationLat, destinationLng);
          await _createPolyline(fallbackRoute, isFallback: true);
          await _createMarkers(
              originLat, originLng, destinationLat, destinationLng);
          _calculateRouteMetrics(fallbackRoute);
          _fitMapToRoute();
          update();

          _showWarningToast('Showing approximate straight-line route');
        } catch (fallbackError) {
          debugPrint('Even fallback route failed: $fallbackError');
          _showErrorToast('Unable to display route on map');
        }
      }
    } finally {
      isPolylineLoading.value = false;
    }
  }

  /// Get polyline coordinates from Google Directions API with multiple fallback strategies
  Future<List<LatLng>> _getPolylineCoordinates(
      double originLat,
      double originLng,
      double destinationLat,
      double destinationLng,
      int retryCount) async {
    debugPrint(
        'Attempting to get route coordinates (attempt ${retryCount + 1})');

    // List of travel modes to try in order
    final travelModes = [
      TravelMode.driving,
      TravelMode.transit,
      TravelMode.walking,
    ];

    // Try different travel modes
    for (int i = 0; i < travelModes.length; i++) {
      try {
        final request = PolylineRequest(
          origin: PointLatLng(originLat, originLng),
          destination: PointLatLng(destinationLat, destinationLng),
          mode: travelModes[i],
          avoidHighways: false, // Allow highways for long distances
          avoidTolls: false, // Allow tolls for better routing
          avoidFerries: false, // Allow ferries if needed
        );

        debugPrint('Trying ${travelModes[i].name} mode...');

        final result = await _polylinePoints.getRouteBetweenCoordinates(
          googleApiKey: AppConstants.googleApiKey,
          request: request,
        );

        if (result.points.isNotEmpty) {
          debugPrint(
              'Route found using ${travelModes[i].name} mode with ${result.points.length} points');
          return result.points
              .map((point) => LatLng(point.latitude, point.longitude))
              .toList();
        } else {
          debugPrint(
              '${travelModes[i].name} mode failed: ${result.errorMessage}');
        }
      } catch (e) {
        debugPrint('Error with ${travelModes[i].name} mode: $e');
      }
    }

    // If all travel modes fail, try with waypoints (for very long distances)
    if (retryCount == 0) {
      try {
        debugPrint('Trying route with waypoints for long distance...');
        return await _getRouteWithWaypoints(
            originLat, originLng, destinationLat, destinationLng);
      } catch (e) {
        debugPrint('Waypoints route failed: $e');
      }
    }

    // Final fallback: create a straight line
    debugPrint('All routing methods failed, creating straight line fallback');
    return _createStraightLineRoute(
        originLat, originLng, destinationLat, destinationLng);
  }

  /// Create route with intermediate waypoints for very long distances
  Future<List<LatLng>> _getRouteWithWaypoints(
    double originLat,
    double originLng,
    double destinationLat,
    double destinationLng,
  ) async {
    // Calculate midpoint for very long routes
    final midLat = (originLat + destinationLat) / 2;
    final midLng = (originLng + destinationLng) / 2;

    final request = PolylineRequest(
      origin: PointLatLng(originLat, originLng),
      destination: PointLatLng(destinationLat, destinationLng),
      wayPoints: [PolylineWayPoint(location: "$midLat,$midLng")],
      mode: TravelMode.driving,
    );

    final result = await _polylinePoints.getRouteBetweenCoordinates(
      googleApiKey: AppConstants.googleApiKey,
      request: request,
    );

    if (result.points.isNotEmpty) {
      return result.points
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();
    }

    throw Exception('Waypoints route failed: ${result.errorMessage}');
  }

  /// Create a straight line route as ultimate fallback
  List<LatLng> _createStraightLineRoute(
    double originLat,
    double originLng,
    double destinationLat,
    double destinationLng,
  ) {
    debugPrint('Creating straight line route as fallback');

    final points = <LatLng>[];

    // Create intermediate points for a smoother line
    const int segments = 10;
    for (int i = 0; i <= segments; i++) {
      final ratio = i / segments;
      final lat = originLat + (destinationLat - originLat) * ratio;
      final lng = originLng + (destinationLng - originLng) * ratio;
      points.add(LatLng(lat, lng));
    }

    return points;
  }

  /// Create polyline on map with different styling for fallback routes
  Future<void> _createPolyline(List<LatLng> coordinates,
      {bool isFallback = false}) async {
    final polyline = Polyline(
      polylineId: const PolylineId('route'),
      color: isFallback ? Colors.orange : AppColors.PRIMARY_COLOR,
      width: _polylineWidth,
      points: coordinates,
      patterns: isFallback
          ? [PatternItem.dash(15), PatternItem.gap(10)] // Dashed for fallback
          : [PatternItem.dash(20), PatternItem.gap(10)], // Normal dashed line
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
    );

    _polylines.add(polyline);

    if (isFallback) {
      debugPrint('Created fallback polyline with ${coordinates.length} points');
    }
  }

  /// Create custom markers for origin and destination
  Future<void> _createMarkers(double originLat, double originLng,
      double destinationLat, double destinationLng) async {
    try {
      final screenSize = MediaQuery.of(Get.context!).devicePixelRatio;
      final markerSize = (Get.width * screenSize / 10).toInt();

      // Origin marker (delivery icon)
      final originIcon =
          await _createCustomMarkerIcon('assets/current.png', markerSize);

      final originMarker = Marker(
        markerId: const MarkerId('origin'),
        position: LatLng(originLat, originLng),
        icon: originIcon,
        infoWindow: const InfoWindow(title: 'Pickup Location'),
      );

      // Destination marker (restaurant icon)
      final destinationIcon =
          await _createCustomMarkerIcon('assets/destination.png', markerSize);

      final destinationMarker = Marker(
        markerId: const MarkerId('destination'),
        position: LatLng(destinationLat, destinationLng),
        icon: destinationIcon,
        infoWindow: const InfoWindow(title: 'Delivery Location'),
      );

      _markers.addAll([originMarker, destinationMarker]);
    } catch (e) {
      debugPrint('Error creating markers: $e');
      // Fallback to default markers
      _createDefaultMarkers(
          originLat, originLng, destinationLat, destinationLng);
    }
  }

  /// Create custom marker icon
  Future<BitmapDescriptor> _createCustomMarkerIcon(
      String assetPath, int size) async {
    final bytes = await HelperFunctions().getBytesFromAsset(assetPath, size);
    return BitmapDescriptor.fromBytes(bytes);
  }

  /// Create default markers as fallback
  void _createDefaultMarkers(double originLat, double originLng,
      double destinationLat, double destinationLng) {
    final originMarker = Marker(
      markerId: const MarkerId('origin_default'),
      position: LatLng(originLat, originLng),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      infoWindow: const InfoWindow(title: 'Pickup Location'),
    );

    final destinationMarker = Marker(
      markerId: const MarkerId('destination_default'),
      position: LatLng(destinationLat, destinationLng),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      infoWindow: const InfoWindow(title: 'Delivery Location'),
    );

    _markers.addAll([originMarker, destinationMarker]);
  }

  /// Calculate route metrics (distance and estimated time)
  void _calculateRouteMetrics(List<LatLng> coordinates) {
    if (coordinates.length < 2) return;

    double distance = 0.0;

    for (int i = 0; i < coordinates.length - 1; i++) {
      distance += _calculateDistanceBetweenPoints(
        coordinates[i].latitude,
        coordinates[i].longitude,
        coordinates[i + 1].latitude,
        coordinates[i + 1].longitude,
      );
    }

    totalDistance.value = distance;

    // Estimate time (assuming average speed of 30 km/h in city)
    final estimatedMinutes = (distance / 30 * 60).round();
    estimatedTime.value = '${estimatedMinutes} min';

    debugPrint('Route distance: ${distance.toStringAsFixed(2)} km');
    debugPrint('Estimated time: ${estimatedTime.value}');
  }

  /// Calculate distance between two points using Haversine formula
  double _calculateDistanceBetweenPoints(
      double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth radius in kilometers

    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);

    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  /// Fit map to show entire route
  void _fitMapToRoute() {
    if (_polylines.isEmpty || _mapController == null) return;

    final bounds = _calculateRouteBounds();

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, _mapBoundsPadding),
    );
  }

  /// Public method to fit map to route
  void fitMapToRoute() => _fitMapToRoute();

  /// Calculate bounds for the route
  LatLngBounds _calculateRouteBounds() {
    final polyline = _polylines.first;
    final points = polyline.points;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  /// Navigate camera to specific location
  Future<void> navigateCamera(double latitude, double longitude,
      {double zoom = _defaultZoom}) async {
    if (_mapController == null) return;

    debugPrint('Moving camera to: ($latitude, $longitude)');

    await _mapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(latitude, longitude),
          zoom: zoom,
        ),
      ),
    );
  }

  /// Clear existing map data
  void _clearMapData() {
    _polylines.clear();
    _markers.clear();
    totalDistance.value = 0.0;
    estimatedTime.value = '';
  }

  /// Validate coordinates
  bool _validateCoordinates(double originLat, double originLng,
      double destinationLat, double destinationLng) {
    return originLat.abs() <= 90 &&
        originLng.abs() <= 180 &&
        destinationLat.abs() <= 90 &&
        destinationLng.abs() <= 180 &&
        originLat != 0 &&
        originLng != 0 &&
        destinationLat != 0 &&
        destinationLng != 0;
  }

  /// Check location permissions
  Future<bool> _checkLocationPermissions() async {
    final status = await Permission.location.status;
    debugPrint('Location permission status: $status');

    switch (status) {
      case PermissionStatus.granted:
        return true;
      case PermissionStatus.permanentlyDenied:
        await openAppSettings();
        return false;
      default:
        final newStatus = await Permission.location.request();
        return newStatus.isGranted;
    }
  }

  /// Get food order details
// Updated controller method
  Future<void> getFoodOrderDetails(
    BuildContext context, {
    required String orderNumber,
  }) async {
    if (orderNumber.isEmpty) {
      _showErrorToast('Order number is required');
      return;
    }

    debugPrint('Fetching order details for: $orderNumber');
    isLoading.value = true;

    try {
      final response = await ApiManager().requestAPi(
        '${ApiConstant.track_orders_url}/$orderNumber',
        method: APIMethod.get,
      );

      if (response == null) {
        throw Exception('No response received');
      }

      final jsonData = jsonDecode(response.toString());

      if (jsonData['status_code'] == 200) {
        final data = trackOrderResponseFromJson(
            response.toString()); // Use response.toString()
        orderDetails.value = data.data;

        debugPrint(
            'Order coordinates: Origin(${orderDetails.value!.pickupLat}, ${orderDetails.value!.pickupLong}) '
            'Destination(${orderDetails.value!.deliveryLat}, ${orderDetails.value!.deliveryLong})');

        // Draw polyline after a short delay to ensure map is ready
        Future.delayed(const Duration(seconds: 2), () {
          if (orderDetails.value != null) {
            drawPolyline(
              originLat: double.parse(orderDetails.value!.pickupLat),
              originLng: double.parse(orderDetails.value!.pickupLong),
              destinationLat: double.parse(orderDetails.value!.deliveryLat),
              destinationLng: double.parse(orderDetails.value!.deliveryLong),
            );
          }
        });
      } else {
        _showErrorToast(
            jsonData['message']?.toString() ?? 'Failed to fetch order details');
      }
    } catch (e) {
      debugPrint('Error fetching order details: $e');
      _showErrorToast('Network error occurred');
    } finally {
      isLoading.value = false;
    }
  }

  /// Get packages orders
  Future<void> getPackagesOrders() async {
    debugPrint('Fetching packages orders');
    isLoading.value = true;

    try {
      final response = await ApiManager().requestAPi(
        ApiConstant.user_get_request_url,
        data: {"user_id": LoggedInUserData.instance.userData!.id},
      );

      if (response == null) {
        throw Exception('No response received');
      }

      final jsonData = jsonDecode(response.toString());

      if (jsonData['status'] == 200) {
        // final data = userOrdersResponseFromJson(response);
        // packagesOrders.value = data.pending;
      } else {
        _showErrorToast(
            jsonData['message']?.toString() ?? 'Failed to fetch orders');
      }
    } catch (e) {
      debugPrint('Error fetching packages orders: $e');
      _showErrorToast('Network error occurred');
    } finally {
      isLoading.value = false;
    }
  }

  /// Show success toast
  void _showSuccessToast(String message) {
    appToastView(title: message);
  }

  /// Show error toast
  void _showErrorToast(String message) {
    appToastView(title: message);
  }

  /// Show info toast
  void _showInfoToast(String message) {
    appToastView(title: message);
  }

  /// Show warning toast
  void _showWarningToast(String message) {
    appToastView(title: message);
  }

  /// Public method to draw polyline (wrapper for the private method)
  Future<void> drawPoliline({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
    int retryCount = 0,
  }) async {
    return drawPolyline(
      originLat: originLat,
      originLng: originLng,
      destinationLat: destinationLat,
      destinationLng: destinationLng,
      retryCount: retryCount,
    );
  }
}
