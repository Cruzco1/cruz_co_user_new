// import 'package:geocoding/geocoding.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:get/get.dart';
// import 'package:truck_dropp/Utils/Loader/app_loader.dart';
// import 'package:truck_dropp/data/data_sources/logged_in_user_data.dart';
// import 'package:truck_dropp/utils/app_imports/app_imports.dart';

// import '../../../utils/Widgets/primary_app_bar.dart';

// // import '../../google_map/app_map_view.dart';
// // import '../../google_map/controller/google_location_controller.dart';

// class EnableLocationScreen extends StatefulWidget {
//   EnableLocationScreen({Key? key}) : super(key: key);

//   @override
//   State<EnableLocationScreen> createState() => _EnableLocationScreenState();
// }

// class _EnableLocationScreenState extends State<EnableLocationScreen> {
//   var controller = Get.put(LocationController());

//   @override
//   void initState() {
//     // controller.getCurrentLocation(isRoute: true);
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: WillPopScope(
//         onWillPop: () async {
//           return false;
//         },
//         child: Column(
//           children: [
//             PrimaryAppBarr(
//               isImage: false,
//               isDivider: false,
//               imageColor: AppColors.WHITE_COLOR,
//               appBarColor: AppColors.PRIMARY_COLOR,
//               middleFontSize: AppDimensions.FONT_SIZE_20,
//               middlefontColor: AppColors.WHITE_COLOR,
//               centerText: 'enable_location_title'.tr,
//             ),
//             Expanded(
//                 child: Stack(
//               children: [
//                 AppMap(
//                   markersList: const [],
//                   // mapController: controller.mapControllertwo,
//                 ),
//                 Positioned(
//                     top: 0,
//                     bottom: 0,
//                     left: 0,
//                     right: 0,
//                     child: Container(
//                       decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                         colors: [
//                           Colors.white.withOpacity(.2),
//                           AppColors.PRIMARY_COLOR
//                         ],
//                       )),
//                       child: Padding(
//                         padding: AppPaddings.defaultPadding,
//                         child: Column(
//                           children: [
//                             const Spacer(),
//                             AppText(
//                                 text: 'current_location'.tr,
//                                 size: 24,
//                                 color: AppColors.WHITE_COLOR,
//                                 fontWeight: FontWeight.w600),
//                             vSizedBox(),
//                             AppText(
//                                 text: 'enable_location'.tr,
//                                 textAlign: TextAlign.center,
//                                 size: 16,
//                                 color: AppColors.WHITE_COLOR,
//                                 fontWeight: FontWeight.w400),
//                             vSizedBox(),
//                             Obx(() {
//                               return controller.currentLoading.isTrue
//                                   ? customLoader(AppColors.PRIMARY_COLOR)
//                                   : AppButton(
//                                       buttonWidth: Get.width,
//                                       buttonRadius:
//                                           AppBorderRadius.BORDER_RADIUS_30,
//                                       buttonName: 'allow_location'.tr,
//                                       buttonColor: AppColors.WHITE_COLOR,
//                                       textColor: AppColors.BLACK,
//                                       onTap: () {
//                                         getCurrentLocationAndAddress();
//                                       });
//                             }),
//                             vSizedBox(height: Get.height * 0.06),
//                           ],
//                         ),
//                       ),
//                     ))
//               ],
//             ))
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> getCurrentLocationAndAddress() async {
//     bool serviceEnabled;
//     LocationPermission permission;

//     // Check if location service is enabled
//     serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//       return Future.error('Location services are disabled.');
//     }

//     // Check for location permission
//     permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) {
//         return Future.error('Location permissions are denied');
//       }
//     }

//     if (permission == LocationPermission.deniedForever) {
//       return Future.error('Location permissions are permanently denied.');
//     }

//     // Get current location
//     Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high);

//     print('Latitude: ${position.latitude}, Longitude: ${position.longitude}');

//     // Get address from coordinates
//     List<Placemark> placemarks =
//         await placemarkFromCoordinates(position.latitude, position.longitude);

//     if (placemarks.isNotEmpty) {
//       Placemark place = placemarks.first;
//       String fullAddress =
//           '${place.name}, ${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';

//       LoggedInUserData.instance.address = fullAddress;
//       LoggedInUserData.instance.latitude = position.latitude.toString();
//       LoggedInUserData.instance.longitude = position.longitude.toString();
//       Get.toNamed(Routes.foodDeliveryMain);
//       print('Address: $fullAddress');
//     }
//   }
// }
