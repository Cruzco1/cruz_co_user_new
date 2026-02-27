import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionHelper {
  /// Request location + other permissions commonly needed
  static Future<Map<Permission, PermissionStatus>> requestAllCommonPermissions() async {
    final permissions = [
      Permission.location,
      Permission.camera,
      Permission.microphone,
      Permission.photos, // iOS
      Permission.storage, // Android
      Permission.notification, // optional
    ];

    return await permissions.request();
  }

  /// Get location if permission granted
  static Future<LatLng?> getCurrentLocationIfPermitted({
    bool showToast = true,
    void Function(String message)? onError,
  }) async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _handleError("Location services are disabled.", onError, showToast);
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _handleError("Location permission denied.", onError, showToast);
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _handleError("Location permissions are permanently denied.", onError, showToast);
        return null;
      }

      // ✅ Permission granted
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return LatLng(position.latitude, position.longitude,);
    } catch (e) {
      _handleError("Failed to get location: $e", onError, showToast);
      return null;
    }
  }
  /// Convert LatLng to human-readable address
  static Future<String?> getAddressFromLatLng(LatLng latLng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        return "${place.name}, ${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}";
      } else {
        return null;
      }
    } catch (e) {
      debugPrint("❗ Failed to get address: $e");
      return null;
    }
  }


  static void _handleError(String message, void Function(String)? onError, bool showToast) {
    if (onError != null) {
      onError(message);
    } else if (showToast) {
      // Replace this with your toast/snackbar logic
      debugPrint("❗ $message");
    }
  }
}
