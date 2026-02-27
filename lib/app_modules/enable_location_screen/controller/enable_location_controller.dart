import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../Utils/app_imports/app_imports.dart';

class EnableLocationController extends GetxController {
  @override
  void onInit() {
    // getUserLocation();
    super.onInit();
  }

  final GeolocatorPlatform _geolocator = GeolocatorPlatform.instance;
  final Rx<LatLng> _userLocation =
      Rx<LatLng>(const LatLng(33.534342, 72.24324));

  LatLng get userLocation => _userLocation.value;

  Future<void> getUserLocation() async {
    try {
      Position position = await _geolocator.getCurrentPosition();
      _userLocation.value = LatLng(position.latitude, position.longitude);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  final _obj = ''.obs;
  set obj(value) => _obj.value = value;
  get obj => _obj.value;
}
