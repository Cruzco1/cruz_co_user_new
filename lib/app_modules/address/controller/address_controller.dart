import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:truck_dropp/utils/Widgets/customSnakbar.dart';

import '../../../Utils/app_imports/app_imports.dart';
import '../../../data/data_sources/logged_in_user_data.dart';
import '../../../data/data_sources/remote/api_manager.dart';
import '../model/user_address_model.dart';

class AddressController extends GetxController {
  //-----------------------------------
  // - onInit
  //-----------------------------------
  @override
  void onInit() {
    getUsersAddress();

    super.onInit();
  }

  var enterPhoneController = TextEditingController();
  PhoneNumber number = PhoneNumber(dialCode: '+1');
  var userPhone = '';

  updateUserPhone(String phone) {
    userPhone = phone;
    update();
  }

  var isEditAddress = false.obs;
  updateIsEditAddress(bool val) {
    isEditAddress.value = val;
    update();
  }

  TextEditingController addressTextController = TextEditingController();
  TextEditingController streetTextController = TextEditingController();
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController countryController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController zipcodeController = TextEditingController();
  TextEditingController countryCodeController = TextEditingController();
  var addressLat = 0.0.obs;
  var addressLng = 0.0.obs;
  updateAddressLatLong(double lat, double lng, String address) {
    addressLat.value = lat;
    addressLng.value = lng;
    addressTextController.text = address;
    update();
  }

  var selectedAddress = 0.obs;
  var selectedLabel = 0.obs;
  var addressTitle = 'Home'.obs;
  var selectedAddressIndex = '0'.obs;

  var updateAddressId = ''.obs;

  updateAddressIdFunction(val) {
    updateAddressId.value = val;
    update();
  }

  updateTitle(String val) {
    addressTitle.value = val;
    update();
  }

  var isLoading = false.obs;
  var userAddresses = <AddressClass>[].obs;

  addUserAddress({
    bool isEdit = false,
  }) async {
    debugPrint(
        '=========================start setAddress get=========================');
    try {
      if (LoggedInUserData.instance.userData!.id == null ||
          // firstNameController.text.isEmpty ||
          // lastNameController.text.isEmpty ||
          addressTextController.text.isEmpty ||
          // zipcodeController.text.isEmpty ||
          // cityController.text.isEmpty ||
          // enterPhoneController.text.isEmpty ||
          // userPhone == '' ||
          addressLat.value == 0.0 ||
          addressLng.value == 0.0) {
        appToastView(title: 'allFieldsReq'.tr);
        return;
      }
      if (!GetUtils.isPhoneNumber(userPhone)) {
        appToastView(title: 'Please add valid number'.tr);
        return;
      }
      isLoading(true);
      var response = await ApiManager().requestAPi(
        !isEdit
            ? ApiConstant.add_user_address
            : "${ApiConstant.update_user_address}/${updateAddressId.value}",
        data: updateAddressId.value == ''
            ? {
                //  'user_id': LoggedInUserData.instance.userData!.id.toString(),
                //   'first_name': firstNameController.text.trim(),
////'last_name': lastNameController.text.trim(),
                //  'phone': userPhone,
                'complete_address': addressTextController.text.trim(),
                'latitude': addressLat.toString(),
                'longitude': addressLng.toString(),
                //  'post_code': zipcodeController.text.trim(),
                // 'street_no': streetTextController.text.trim(),
                // 'city': cityController.text.trim(),
                'title': addressTitle.value,
              }
            : {
                // 'user_id': LoggedInUserData.instance.userData!.id.toString(),
                // 'address_id': updateAddressId.value,
                //  'first_name': firstNameController.text.trim(),
                //  'last_name': lastNameController.text.trim(),
                // 'phone': userPhone,
                'complete_address': addressTextController.text.trim(),
                'latitude': addressLat.toString(),
                'longitude': addressLng.toString(),
                //  'post_code': zipcodeController.text.trim(),
                //   'street_no': streetTextController.text.trim(),
                //  'city': cityController.text.trim(),
                'title': addressTitle.value,
              },
      );
      var jsonData = jsonDecode(response.toString());
      if (response != null) {
        if (jsonData['status_code'] == 200) {
          await getUsersAddress();
          if (isEdit) {
            customSnackBar(title: jsonData['message'].toString());
            // customSnackBar(title: 'Address updated successfully');
          } else {
            customSnackBar(title: jsonData['message'].toString());
          }

          update();
          firstNameController.clear();
          lastNameController.clear();
          addressTextController.clear();
          zipcodeController.clear();
          streetTextController.clear();
          cityController.clear();
          userPhone = '';
          Get.back(result: true);
        } else {}
      } else {}
      isLoading(false);
    } catch (e) {
      isLoading(false);

      debugPrint(e.toString());
    }
  }

  Map<String, String> getPhoneAndCountryCode(String str) {
    String phone = str.substring(str.length - 10);
    String countryCode = str.substring(0, str.length - 10);
    return {'phone': phone, 'code': countryCode};
  }

  fillAddressInfo({AddressClass? addressData}) {
    if (LoggedInUserData.instance.userData != null) {
      firstNameController.text = LoggedInUserData.instance.userData!.firstName;
      lastNameController.text = LoggedInUserData.instance.userData!.lastName;
      debugPrint(LoggedInUserData.instance.userData!.phone);
      userPhone = LoggedInUserData.instance.userData!.phone;
      //   if (addressData != null) {
      // //  var data = getPhoneAndCountryCode(addressData.phone);
      //   debugPrint('this is country code data $data');
      //   enterPhoneController.text = data['phone'].toString();
      //   try {
      //     if (data['code'].toString() == '+1') {
      //       number = PhoneNumber(isoCode: 'US');
      //     } else {
      //       var code = PhoneNumber.getISO2CodeByPrefix(data['code'].toString());
      //       debugPrint('this is country code in address $code');
      //       number = PhoneNumber(isoCode: code);
      //     }
      // } catch (e) {
      //   debugPrint('error to get country code$e');
      // }
      // addressController.number = PhoneNumber(
      //     dialCode: LoggedInUserData.instance.userData!.phone);
    } else {
      var data =
          getPhoneAndCountryCode(LoggedInUserData.instance.userData!.phone);
      debugPrint('this is country code data $data');
      enterPhoneController.text = data['phone'].toString();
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

      // addressController.number = PhoneNumber(
      //     dialCode: LoggedInUserData.instance.userData!.phone);
    }
  }

  getUsersAddress() async {
    debugPrint(
        '=========================Get User Addresses=========================');
    // try {
    // if (storageBox.read(StorageConstants.loggedInData) == null ||
    //     LoggedInUserData.instance.userData == null) {
    //   return;
    // }
    // isLoading(true);
    // var response = await ApiManager()
    //     .requestAPi('${ApiConstant.get_user_address}', method: APIMethod.get);
    // var jsonData = jsonDecode(response.toString());
    // debugPrint('response from getUserAddress controller $response');
    // if (response != null) {
    //   if (jsonData['status_code'] == 200) {
    //     var data = userAddressesResponseFromJson(response);
    //     userAddresses.value = data.data;
    //     update();
    //   } else {}
    // } else {}
    // isLoading(false);
    // } catch (e) {
    //   isLoading(false);
    //   debugPrint(e.toString());
    // }
  }

  deleteAddress(
    String addressId,
  ) async {
    debugPrint(
        '=========================Deleting User Addresses=========================');

    isLoading(true);
    var response = await ApiManager().requestAPi(
      "${ApiConstant.delete_user_address}/$addressId",
      method: APIMethod.get,
    );
    var jsonData = jsonDecode(response.toString());
    if (response != null) {
      if (jsonData['status'] == 200) {
        // Get.back();
        await getUsersAddress();
        customSnackBar(title: jsonData['message']);
        isLoading(false);
      } else {
        isLoading(false);
      }
    }
  }
}
