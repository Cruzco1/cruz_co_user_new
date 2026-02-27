import 'package:flutter/foundation.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:truck_dropp/data/data_sources/logged_in_user_data.dart';
import 'package:truck_dropp/data/data_sources/remote/api_manager.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';
import 'package:truck_dropp/utils/constants/app_constants.dart';
import 'package:url_launcher/url_launcher.dart';

import '../model/location_model.dart';
import '../view/enter_pickup_location.dart';

class LocationController extends GetxController {
  var center = Rx<LatLng>(const LatLng(0, 0));

  void updateCenterCameraPosition(CameraPosition position) {
    center.value = position.target;
  }

  fillAddressInfo() {
    if (LoggedInUserData.instance.userData != null) {
      senderFirstName.value.text =
          LoggedInUserData.instance.userData!.firstName!;
      senderLastName.value.text = LoggedInUserData.instance.userData!.lastName!;
      debugPrint(LoggedInUserData.instance.userData!.phone);
      userPhone = LoggedInUserData.instance.userData!.phone;
      var data =
          getPhoneAndCountryCode(LoggedInUserData.instance.userData!.phone);
      debugPrint('this is phone data $data');
      senderPhone.text = data['phone'].toString();
      try {
        if (data['code'].toString() == '+1') {
          number = PhoneNumber(isoCode: 'US');
        } else {
          var code = PhoneNumber.getISO2CodeByPrefix(data['code'].toString());
          debugPrint('this is country code in address $code');
          number = PhoneNumber(isoCode: code);
        }
      } catch (e) {
        debugPrint('error to get country code$e');
      }
    }
  }

  Map<String, String> getPhoneAndCountryCode(String str) {
    String phone = str.substring(str.length - 10);
    String countryCode = str.substring(0, str.length - 10);
    return {'phone': phone, 'code': countryCode};
  }

  var setAddLat = 0.0.obs;
  var setAddLng = 0.0.obs;
  var pickupLocation = ''.obs;
  var dropOffLocation = ''.obs;

  updatePickupLocation(val) {
    pickupLocation.value = val;
    update();
  }

  updateDropOffLocation(val) {
    dropOffLocation.value = val;
    update();
  }

  var senderFirstName = TextEditingController().obs;
  var senderLastName = TextEditingController().obs;
  var pickupAddressInstruct = TextEditingController().obs;

  var receiverFirstName = TextEditingController().obs;
  var receiverLastName = TextEditingController().obs;
  var dropOffInstruct = TextEditingController().obs;

  var senderPhone = TextEditingController();
  PhoneNumber number = PhoneNumber(isoCode: 'EG');
  var userPhone = '';

  updateUserPhone(String phone) {
    userPhone = phone;
    update();
  }

  var receiverPhone = TextEditingController();
  var receiverPhoneNumber = '';

  updateReceiverPhone(String phone) {
    receiverPhoneNumber = phone;
    update();
  }

  @override
  void onInit() {
    super.onInit();
  }

  var selectedAddress = 0.obs;

  var locationSearchController = TextEditingController().obs;
  var checkController = true.obs;
  var searchValue = ''.obs;

  updateStatus(var value) {
    checkController.value = value;
    update();
  }

  // PolyLines code
  Set<Polyline> polyLineResult = {};
  PolylinePoints polylinePoints = PolylinePoints();
  Map<PolylineId, Polyline> polyLines = {};
  double totalDistance = 0;
  final List<Marker> mapMarkersList = <Marker>[];

  addPolyLine(List<LatLng> polylineCoordinates) {
    PolylineId id = const PolylineId("poly");
    Polyline polyline = Polyline(
      polylineId: id,
      color: AppColors.PRIMARY_COLOR,
      points: polylineCoordinates,
      width: 4,
    );
    polyLineResult.add(polyline);
    polyLines[id] = polyline;
  }

  fitPolyLineToMap(Set<Polyline> p) {
    double minLat = p.first.points.first.latitude;
    double minLong = p.first.points.first.longitude;
    double maxLat = p.first.points.first.latitude;
    double maxLong = p.first.points.first.longitude;
    p.forEach((poly) {
      poly.points.forEach((point) {
        if (point.latitude < minLat) minLat = point.latitude;
        if (point.latitude > maxLat) maxLat = point.latitude;
        if (point.longitude < minLong) minLong = point.longitude;
        if (point.longitude > maxLong) maxLong = point.longitude;
      });
    });
    mapControllertwo!.moveCamera(CameraUpdate.newLatLngBounds(
        LatLngBounds(
            southwest: LatLng(minLat, minLong),
            northeast: LatLng(maxLat, maxLong)),
        60));
  }

  List<LatLng> polylineCoordinates = [];
  var polyLoading = false.obs;

  drawPolyLine(
      {double originLat = 0.0,
      double originLong = 0.0,
      double destinationLat = 0.0,
      double destinationlang = 0.0}) async {
    if (await checkLocationPermissions()) {
      debugPrint('creating poly-lines');
      await navigateCamera(originLat, originLong);
      PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
        googleApiKey: AppConstants.googleApiKey,
        request: PolylineRequest(
          mode: TravelMode.driving,
          origin: PointLatLng(originLat, originLong),
          destination: PointLatLng(destinationLat, destinationlang),
        ),
      );

      if (result.points.isEmpty) {
        result = await polylinePoints.getRouteBetweenCoordinates(
          googleApiKey: AppConstants.googleApiKey,
          request: PolylineRequest(
            mode: TravelMode.driving,
            origin: PointLatLng(originLat, originLong),
            destination: PointLatLng(destinationLat, destinationlang),
          ),
        );
      }

      mapMarkersList.add(
        Marker(
          onTap: () {},
          icon: BitmapDescriptor.defaultMarker,
          markerId: const MarkerId('origin'),
          position: LatLng(originLat, originLong),
        ),
      );
      mapMarkersList.add(
        Marker(
          onTap: () {},
          icon: BitmapDescriptor.defaultMarker,
          markerId: const MarkerId('destination'),
          position: LatLng(destinationLat, destinationlang),
        ),
      );

      if (result.points.isNotEmpty) {
        result.points.forEach((PointLatLng point) {
          polylineCoordinates.add(LatLng(point.latitude, point.longitude));
        });
        debugPrint('drawing the lines');
      } else {
        debugPrint(result.errorMessage);
      }

      addPolyLine(polylineCoordinates);
      fitPolyLineToMap(polyLineResult);
      update();
    }
  }

  Future<bool> checkLocationPermissions() async {
    PermissionStatus status = await Permission.location.status;
    if (status.isGranted) {
      return true;
    } else if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    } else {
      status = await Permission.location.request();
      if (status.isGranted) {
        return true;
      } else {
        return false;
      }
    }
  }

  void findPlaces({String placeName = ''}) async {
    debugPrint('🔍 Searching for place: $placeName');

    if (placeName.isNotEmpty) {
      String autoCompleteUrl =
          "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$placeName&key=${AppConstants.googleApiKey}&sessiontoken=1234567890&components";

      debugPrint('🌐 API URL: $autoCompleteUrl');

      var res = await RequestAssistant.getRequest(autoCompleteUrl);

      if (res == "failed") {
        debugPrint("❌ Places Prediction failed");
        return;
      }

      if (res["status"] == "OK") {
        var predictions = res["predictions"];
        var placeList = (predictions as List).map((e) {
          return PlacePredictions.fromJson(e);
        }).toList();

        updatePlacePredictions(placeList);
        debugPrint("✅ Found ${placeList.length} places");
      } else {
        debugPrint("⚠️ Google API status: ${res["status"]}");
      }
    }
  }

  void launchGoogleMaps(double lat, double lng) async {
    var url = 'google.navigation:q=${lat.toString()},${lng.toString()}';
    var fallbackUrl =
        'https://www.google.com/maps/search/?api=1&query=${lat.toString()},${lng.toString()}';
    try {
      bool launched =
          await launch(url, forceSafariVC: false, forceWebView: false);
      if (!launched) {
        await launch(fallbackUrl, forceSafariVC: false, forceWebView: false);
      }
    } catch (e) {
      await launch(fallbackUrl, forceSafariVC: false, forceWebView: false);
    }
  }

  var showSearch = false.obs;
  var showDate = "".obs;
  var date = "".obs;
  var time = "30".obs;

  var lat = 0.0.obs;
  var lang = 0.0.obs;

  var isLoading = false.obs;
  var currentAddress = ''.obs;
  var isShow = false.obs;
  late Position currentLocation;
  var distance = 0.0.obs;
  var isProceeded = false.obs;

  var userLatitude = 0.0;
  var userLongitude = 0.0;

  updateUserLatLong({double lat = 0.0, double long = 0.0}) {
    userLatitude = lat;
    userLongitude = long;
    update();
  }

  var searchDuration = '0'.obs;
  GoogleMapController? mapController;
  GoogleMapController? mapControllertwo;
  Rx<MapType> mapType = MapType.normal.obs;
  var addressController = TextEditingController().obs;
  var userSelectedLocation = 'Loading...'.obs;

  double addressLat = 0.0;
  double addressLng = 0.0;

  updateDropOffLatLong(double lat, double lng, String address) {
    addressLat = lat;
    addressLng = lng;
    addressController.value.text = address;
    update();
  }

  TextEditingController mainaddressController = TextEditingController();
  var placePredictionsList = [].obs;

  updatePlacePredictions(var placesList) {
    placePredictionsList.value = placesList;
    update();
  }

  updateLatLong(double latitude, double longitude) {
    lat.value = latitude;
    lang.value = longitude;
    updateCameraPosition(latitude, longitude);
    debugPrint('📍 Coordinates updated: $latitude, $longitude');
    update();
  }

  var isUpdateFromMap = false.obs;
  updateFromMap(bool val) {
    isUpdateFromMap.value = val;
    update();
  }

  CameraPosition initialCamera = const CameraPosition(
    target: LatLng(48.8561, 2.2930),
    zoom: 14,
  );

  updateCameraPosition(double lat, double long) {
    initialCamera = CameraPosition(
      target: LatLng(lat, long),
      zoom: 16,
    );
  }

  // ✅ FIXED: Always updates address properly
  updateAddressLocation(String address) {
    if (address.isEmpty) {
      debugPrint('⚠️ Empty address provided to updateAddressLocation');
      return;
    }

    addressController.value.text = address;
    userSelectedLocation.value = address;
    update();

    debugPrint('✅ Address updated: $address');
    debugPrint('✅ TextField value: ${addressController.value.text}');
  }

  // ✅ FIXED: Returns empty string instead of null
  Future<String> getAddressFromLatLng(double lat, double lng) async {
    String host = 'https://maps.google.com/maps/api/geocode/json';
    final url =
        '$host?key=${AppConstants.googleApiKey}&language=en&latlng=$lat,$lng';
    debugPrint('🌍 Fetching address: $url');

    if (lat == 0 || lng == 0) {
      debugPrint('❌ Invalid coordinates: lat=$lat, lng=$lng');
      return '';
    }

    try {
      var response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        Map jsondata = jsonDecode(response.body);
        debugPrint('📍 API Response: ${jsondata["status"]}');

        if (jsondata["results"] != null &&
            jsondata["results"].isNotEmpty &&
            jsondata["results"][0]["formatted_address"] != null) {
          String formattedAddress = jsondata["results"][0]["formatted_address"];
          debugPrint('✅ Address found: $formattedAddress');

          // Update address in controller
          updateAddressLocation(formattedAddress);
          return formattedAddress;
        } else {
          debugPrint('❌ No results in response');
          return '';
        }
      } else {
        debugPrint('❌ API error: ${response.statusCode}');
        return '';
      }
    } catch (e) {
      debugPrint('❌ Exception in getAddressFromLatLng: $e');
      return '';
    }
  }

  // ✅ FIXED: Proper location update from search
  Future<void> getLatLongWithPlaceId(String placeId) async {
    isLoading(true);
    debugPrint('🔍 Getting location for placeId: $placeId');

    try {
      var response = await ApiManager().requestAPi(
        baseUrl: 'https://maps.googleapis.com/maps/api/',
        'place/details/json?placeid=$placeId&key=${AppConstants.googleApiKey}',
        data: {},
      );

      if (response != null) {
        var data = placesApiAddressModelFromJson(response);

        double newLat = data.result.geometry.location.lat;
        double newLng = data.result.geometry.location.lng;

        debugPrint('📍 New coordinates: $newLat, $newLng');

        // Update coordinates
        updateLatLong(newLat, newLng);

        // Get address for these coordinates
        String address = await getAddressFromLatLng(newLat, newLng);

        if (address.isNotEmpty) {
          debugPrint('✅ Address fetched: $address');
          updateAddressLocation(address);
        }

        // Animate camera if controller exists
        if (mapController != null) {
          await mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: LatLng(newLat, newLng),
                zoom: 16,
              ),
            ),
          );
        }

        isLoading(false);
        debugPrint('✅ Location updated successfully');
      } else {
        isLoading(false);
        debugPrint('❌ No response from Places API');
      }
    } catch (e) {
      isLoading(false);
      debugPrint('❌ Error in getLatLongWithPlaceId: $e');
    }
  }

  var markersList = <Marker>[].obs;
  var markers = <Marker>[].obs;
  var selectedMarker = ''.obs;

  updateSelectedMarker(String val) {
    selectedMarker.value = val;
    debugPrint('selectedMarkerId $selectedMarker');
    update();
  }

  getMarkers(var list) async {
    debugPrint('--- getMarkers ----');
    final Uint8List markerBitMap = await HelperFunctions().getBytesFromAsset(
        'assets/Images/shopMarkerIconAndroid.png', (Get.height * 0.15).toInt());
    final Uint8List markerBitMapFill = await HelperFunctions()
        .getBytesFromAsset(
            'assets/Images/Frame 43.png', (Get.height * 0.15).toInt());
    final Uint8List currentIcon = await HelperFunctions().getBytesFromAsset(
        "assets/Images/mapPin2.png", (Get.height * 0.16).toInt());
    markersList.clear();
    markers.clear();

    final livePosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    markersList.add(Marker(
      markerId: const MarkerId('current'),
      icon: BitmapDescriptor.fromBytes(currentIcon),
      position: LatLng(lat.value, lang.value),
      onTap: () {
        appToastView(title: 'Mylocation'.tr);
      },
    ));

    for (var i = 0; i < list.length; i++) {
      var marker = Marker(
        markerId: MarkerId(list[i].id.toString()),
        icon: selectedMarker.value == list[i].id.toString()
            ? BitmapDescriptor.fromBytes(markerBitMapFill)
            : BitmapDescriptor.fromBytes(markerBitMap),
        position: LatLng(list[i].getLat(), list[i].getLong()),
        onTap: () {
          markersList.removeWhere(
              (element) => element.markerId.toString() == selectedMarker.value);
          markersList.add(Marker(
            markerId: MarkerId(list[i].id.toString()),
            icon: BitmapDescriptor.fromBytes(markerBitMapFill),
            position: LatLng(list[i].getLat(), list[i].getLong()),
            onTap: () {},
          ));
          Get.back();
        },
      );
      markers.add(marker);
    }
    markersList.addAll(markers);
    debugPrint('Markers list: ${markersList.length}');
    update();
  }

  navigateCamera(double latitude, double longitude) async {
    debugPrint('🎥 Moving camera to: $latitude, $longitude');
    await mapControllertwo?.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(zoom: 16, target: LatLng(latitude, longitude))));
    debugPrint('✅ Camera moved');
    update();
  }

  navigateCameraAddAddress(double latitude, double longitude) async {
    debugPrint('🎥 Moving camera to: $latitude, $longitude');
    await mapController?.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(latitude, longitude), zoom: 16)));
    update();
  }

  void locationPosition() async {
    debugPrint('--locationPosition');
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    currentLocation = position;
    lat.value = position.latitude;
    lang.value = position.longitude;
    navigateCamera(position.latitude, position.longitude);

    debugPrint(
        "Current position: ${LatLng(position.latitude, position.longitude)}");
  }

  updateLocationTile(val) {
    showSearch.value = val;
    update();
  }

  updateDateTime(val) {
    showDate.value = localizeMonth(val);
    date.value = DateFormat('yyyy-MM-dd').format(val);
    time.value = DateFormat('HH:mm').format(val);
    update();
  }

  updateDateTimeOnly(val) {
    debugPrint('time changed $val');
    date.value = DateFormat('yyyy-MM-dd').format(val);
    time.value = DateFormat('HH:mm:ss').format(val);
    update();
  }

  var currentLoading = false.obs;

  getCurrentLocation({bool isRoute = false}) async {
    debugPrint('🎯 Getting current location');

    if (await checkLocationPermissions()) {
      debugPrint('✅ Permission granted');
      try {
        currentLoading(true);
        final livePosition = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);

        updateUserLatLong(
            lat: livePosition.latitude, long: livePosition.longitude);
        navigateCamera(livePosition.latitude, livePosition.longitude);

        String userAddress = await getAddressFromLatLng(
            livePosition.latitude, livePosition.longitude);

        lat.value = livePosition.latitude;
        lang.value = livePosition.longitude;
        LoggedInUserData.instance.address = userAddress;
        LoggedInUserData.instance.latitude = livePosition.latitude.toString();
        LoggedInUserData.instance.longitude = livePosition.longitude.toString();

        if (isRoute) {
          currentLoading(false);
        } else {
          currentLoading(false);
          Get.back(result: {
            'address': userAddress,
            'lat': livePosition.latitude,
            'lng': livePosition.longitude
          });
        }
        update();
      } catch (e) {
        currentLoading(false);
        debugPrint('❌ Error getting location: $e');
      }
    } else {
      currentLoading(false);
      debugPrint('❌ Permission denied');
    }
  }
}

class RequestAssistant {
  static Future<dynamic> getRequest(String url) async {
    debugPrint('🌐 Making request to: $url');
    http.Response response = await http.get(Uri.parse(url));

    try {
      if (response.statusCode == 200) {
        String jsonData = response.body;
        var decodeData = jsonDecode(jsonData);
        return decodeData;
      } else {
        debugPrint('❌ Request failed: ${response.statusCode}');
        return 'failed';
      }
    } catch (exp) {
      debugPrint('❌ Exception: $exp');
      return 'failed';
    }
  }
}
