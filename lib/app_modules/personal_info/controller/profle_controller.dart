import 'package:dio/dio.dart' as dio;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../Utils/app_imports/app_imports.dart';
import '../../../data/data_sources/logged_in_user_data.dart';
import '../../../data/data_sources/remote/api_manager.dart';
import '../../auth/login/Model/auth_api_response.dart';

class PersonalInfoController extends GetxController {
  @override
  void onInit() {
    updateUserInfo();
    super.onInit();
  }

//   user_id:138
// //gender:Male
//   first_name:Mike
//   last_name:
  var isLoading = false.obs;
  updateUserProfile() async {
    //  try {
    isLoading(true);
    var response = await ApiManager().requestAPi(ApiConstant.update_profile_url,
        isMultiPart: true,
        multiPartData: profileImage.contains('cache')
            ? dio.FormData.fromMap({
                'user_id': LoggedInUserData.instance.userData!.id.toString(),
                'first_name': firsNameController.text.trim(),
                'last_name': lastNameController.text.trim(),
                'image': await dio.MultipartFile.fromFile(profileImage.value),
              })
            : dio.FormData.fromMap({
                'user_id': LoggedInUserData.instance.userData!.id.toString(),
                'first_name': firsNameController.text.trim(),
                'last_name': lastNameController.text.trim(),
              }));

    if (response != null) {
      var data = authApiResponseFromJson(response);
      var jsonData = jsonDecode(response.toString());
      if (jsonData['status_code'] == 200) {
        LoggedInUserData.instance.userData = data.data!;
        // LoggedInUserData.instance.productBaseUrl = data.data!.baseUrl;
        storageBox.write(StorageConstants.loggedInData, jsonEncode(jsonData));
        firsNameController.text = data.data!.firstName;
        lastNameController.text = data.data!.lastName;
        profileImage.value = data.data!.image ?? '';
        update();
        Get.back(result: true);
        //LoggedInUserData.instance.userData.r
        appToastView(title: jsonData['message'].toString());
      } else {
        appToastView(title: jsonData['message'].toString());
      }
    } else {}

    isLoading(false);
    // } catch (e) {
    //   isLoading(false);
    //   debugPrint(e.toString());
    // }
    // }
  }

  final _obj = ''.obs;
  set obj(value) => _obj.value = value;
  get obj => _obj.value;

  TextEditingController firsNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  var profileImage = ''.obs;

  updateUserInfo() {
    firsNameController.text =
        LoggedInUserData.instance.userData!.firstName.toString();
    lastNameController.text =
        LoggedInUserData.instance.userData!.lastName.toString();
    emailController.text = LoggedInUserData.instance.userData!.email.toString();
    phoneController.text = LoggedInUserData.instance.userData!.phone.toString();
    profileImage.value = LoggedInUserData.instance.userData!.image ?? '';
  }

  Future<String> pickImage(bool isCamera) async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(
        source: isCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 80);

    if (pickedImage != null) {
      return pickedImage.path;
    } else {
      return '';
    }
  }

  deleteUserAccount() async {
    debugPrint(
        '=========================Delete user account ${LoggedInUserData.instance.userData!.id.toString()}========================');
    isLoading(true);
    try {
      var response = await ApiManager()
          .requestAPi(ApiConstant.delete_account_url, method: APIMethod.get);
      var jsonData = jsonDecode(response.toString());

      debugPrint('response from controller $response');

      if (response != null) {
        if (jsonData['status_code'] == 200) {
          await storageBox.remove(StorageConstants.loggedInData);
          LoggedInUserData.instance.userData = null;
          await FirebaseAuth.instance.signOut();
          Get.offAllNamed(Routes.mainAuthScreen);
          isLoading(false);
        } else {
          isLoading(false);
          appToastView(title: jsonData['message'].toString());
        }
      } else {
        isLoading(false);
      }
    } catch (e) {
      isLoading(false);
    }
  }
}
