import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../app_imports/app_imports.dart';
import '../../../constants/app_constants.dart';

class DeliveryMapControllerController extends GetxController {
  var pickupUpdatedLocation = ''.obs;
  var dropOffLocation = ''.obs;
  var pickupLat = ''.obs;
  var pickupLng = ''.obs;

  var dropOffLat = ''.obs;
  var dropOffLng = ''.obs;

  double addressLat = 0.0;
  double addressLng = 0.0;

  updateAddressLatLong(double lat, double lng, String address) {
    addressLat = lat;
    addressLng = lng;
    pickupUpdatedLocation.value = address;
    update();
  }

  updatePickupLatLng(lat, lng) {
    pickupLat.value = lat.toString();
    pickupLng.value = lng.toString();
    debugPrint("-----------LatLng---${pickupLat.toString()}");
    debugPrint("-----------LatLng---${pickupLng.toString()}");
    update();
  }

  updateDropOffLatLng(lat, lng) {
    dropOffLat.value = lat.toString();
    dropOffLng.value = lng.toString();
    update();
  }

  updateLocation(val) {
    pickupUpdatedLocation.value = val ?? '';
    debugPrint("${pickupUpdatedLocation.toString()}-----------address---");
    update();
  }

  updateDropOffLocation(val) {
    dropOffLocation.value = val ?? '';
    update();
  }

  // FIXED: Returns empty string instead of null
  Future<String> getAddressFromLatLng(double lat, double lng) async {
    String host = 'https://maps.google.com/maps/api/geocode/json';
    final url =
        '$host?key=${AppConstants.googleApiKey}&language=en&latlng=$lat,$lng';
    debugPrint('🌍 Fetching address from: $url');

    if (lat == 0 || lng == 0) {
      debugPrint('❌ Invalid coordinates: lat=$lat, lng=$lng');
      return '';
    }

    try {
      var response = await http.get(Uri.parse(url));
      debugPrint('📡 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        Map jsondata = jsonDecode(response.body);
        debugPrint('📍 Address data: $jsondata');

        if (jsondata["results"] != null &&
            jsondata["results"].isNotEmpty &&
            jsondata["results"][0]["formatted_address"] != null) {
          String formattedAddress = jsondata["results"][0]["formatted_address"];
          debugPrint('✅ Formatted Address: $formattedAddress');
          return formattedAddress;
        } else {
          debugPrint('❌ No results found in response');
          return '';
        }
      } else {
        debugPrint('❌ API Error: ${response.statusCode}');
        return '';
      }
    } catch (e) {
      debugPrint('❌ Exception in getAddressFromLatLng: $e');
      return '';
    }
  }
}
