import '../../app_modules/auth/login/Model/auth_api_response.dart';

class LoggedInUserData {
  UserData? userData;
  String? cuisineImageBaseUrl;
  String? popularRestaurantBaseUrl;
  String? productBaseUrl;
  String? restLogoBaseUrl;
  String? latitude;
  String? longitude;
  String? address;
  String? addressName;

  String? profileBaseUrl;
  String? addressId;
  LoggedInUserData._privateConstructor();
  static LoggedInUserData get instance => _instance;
  static final LoggedInUserData _instance =
      LoggedInUserData._privateConstructor();
  factory LoggedInUserData() {
    return _instance;
  }
}
