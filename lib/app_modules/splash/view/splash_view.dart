import 'package:get/get.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
import 'package:truck_dropp/app_modules/auth/login/Model/auth_api_response.dart';
import 'package:truck_dropp/app_modules/bottom_navigation_bar/bottom_navigation_bar.dart';
import 'package:truck_dropp/app_modules/cruz_home/cruz_home.dart';

import '../../../data/data_sources/logged_in_user_data.dart';
import '../../address/controller/address_controller.dart';
// import '../../address/controller/address_controller.dart';
// import '../../bottom_bar/bottom_bar.dart';

class SplashScreenView extends StatefulWidget {
  const SplashScreenView({Key? key}) : super(key: key);

  @override
  State<SplashScreenView> createState() => _SplashScreenViewState();
}

class _SplashScreenViewState extends State<SplashScreenView> {
  bool animate = false;

  @override
  void initState() {
    super.initState();
    debugPrint("initState - _SplashScreenViewState");

    Future.delayed(Duration.zero, () {
      startAnimation();
    });
  }

  final addressController = Get.put(AddressController());

  Future<void> startAnimation() async {
    // if (GetPlatform.isAndroid) {
    //   await Future.delayed(const Duration(milliseconds: 500));
    // }

    setState(() {
      animate = true;
    });

    // if (GetPlatform.isAndroid) {
    //   await Future.delayed(const Duration(milliseconds: 500));
    // }
    storageBox.remove(StorageConstants.loginRoutes);
    if (storageBox.read(StorageConstants.loggedInData) == null) {
      debugPrint('login null');
    } else {
      debugPrint('login exist');
      var data = storageBox.read(StorageConstants.loggedInData);
      var authData = AuthApiResponse.fromJson(jsonDecode(data));
      LoggedInUserData.instance.userData = authData.data!;
      // LoggedInUserData.instance.profileBaseUrl = authData.data!.baseUrl;
      await addressController.getUsersAddress();
      if (LoggedInUserData.instance.address == null) {
        var index = 0;
        if (box.read('saveAddressKey') != null) {
          index = addressController.userAddresses.indexWhere(
              (element) => element.id.toString() == box.read('saveAddressKey'));
        }
        debugPrint('${addressController.userAddresses.length}: $index');
        if (index < 0) {
          index = 0;
        }
        if (addressController.userAddresses.isNotEmpty) {
          setState(() {
            LoggedInUserData.instance.address =
                addressController.userAddresses[index].completeAddress;
            LoggedInUserData.instance.latitude =
                addressController.userAddresses[index].latitude.toString();
            LoggedInUserData.instance.longitude =
                addressController.userAddresses[index].longitude.toString();
            LoggedInUserData.instance.addressId =
                box.read('saveAddressKey') ?? '';
            addressController.selectedAddressIndex.value =
                box.read('saveAddressKey') ?? '';
            debugPrint(
                'saved address id ${addressController.selectedAddressIndex.value}');
          });
        }
      }
      // Get.put(FoodMainController()).firstLoadHomeData();
      debugPrint('singleton data${LoggedInUserData.instance.userData}');
    }

    if (storageBox.read(StorageConstants.loggedInData) == null) {
      // if (storageBox.read(StorageConstants.skipOnBoarding) == true) {
      // if (storageBox.read(StorageConstants.skipGuestMode) == true) {
      //   Get.offAllNamed(Routes.enableLocation);
      // } else {
      Get.offAllNamed('mainAuthScreen');
      // }
      // } else {
      //   Get.toNamed('IntroductionAnimationScreen');
      // }
    } else {
      var addressController = Get.put(AddressController());
      await addressController.getUsersAddress();
      if (addressController.userAddresses.isEmpty) {
        Get.offAll(CustomBottomNavBar());
        //  Get.offAllNamed(Routes.foodDeliveryMain);
      } else {
         Get.offAll(CustomBottomNavBar());
      //  Get.offAll(MainBottomNavScreen());

        // Get.offAllNamed(Routes.foodDeliveryMain);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        //  backgroundColor: AppColors.PRIMARY_COLOR_Dark,
        body: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GetPlatform.isAndroid
            ? Align(
                alignment: Alignment.center,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 1000),
                  opacity: animate ? 1 : 0,
                  child: Image.asset(
                    AppImages.logoPng,
                    height: Get.height * 0.2,
                    //     width: Get.width / 2,
                    fit: BoxFit.cover,
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ],
    ));
  }
}
