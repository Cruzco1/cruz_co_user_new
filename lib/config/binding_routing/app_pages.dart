import 'package:get/get.dart';
import 'package:truck_dropp/app_modules/auth/main_auth_screen/view/main_auth_screen.dart';
// import 'package:truck_dropp/app_modules/Vouchers/View/vouchers_list_view.dart';
import 'package:truck_dropp/app_modules/auth/signup/view/signup.dart';
// import 'package:truck_dropp/app_modules/enable_location_screen/view/enter_pickup_location.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

import '../../app_modules/auth/login/view/login.dart';
import 'app_bindings.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initialRoute = Routes.initialRoute;

  // static const INITIAL = Routes.HOME;

  static final routes = [
    GetPage(
      name: _Paths.initialRoute,
      transition: Transition.rightToLeft,
      page: () => const SplashScreenView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: _Paths.introductionAnimationScreen,
      transition: Transition.rightToLeft,
      page: () => const OnboardingScreen(),
      binding: IntroductionAnimationBinding(),
    ),
    GetPage(
      name: _Paths.mainAuthScreen,
      transition: Transition.rightToLeft,
      page: () => MainAuthScreen(),
      binding: MainAuthBinding(),
    ),
    GetPage(
      name: _Paths.enterPhone,
      transition: Transition.rightToLeft,
      page: () => EnterPhoneScreen(),
      binding: EnterPhoneBinding(),
    ),
    GetPage(
      name: _Paths.otpScreen,
      transition: Transition.rightToLeft,
      page: () => OtpScreen(),
      binding: OtpBinding(),
    ),
    GetPage(
      name: _Paths.loginScreen,
      transition: Transition.rightToLeft,
      page: () => LoginScreen(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.signUp,
      transition: Transition.rightToLeft,
      page: () => SignUpScreen(),
      binding: SignUpBinding(),
    ),
    // GetPage(
    //   name: _Paths.enableLocation,
    //   transition: Transition.rightToLeft,
    //   page: () => EnableLocationScreen(),
    //   binding: EnableLocationBinding(),
    // ),
    // GetPage(
    //   name: _Paths.dashBoard,
    //   transition: Transition.rightToLeft,
    //   page: () => Dashboard(),
    //   binding: DashboardBinding(),
    // ),
    // GetPage(
    //   name: _Paths.orderSuccess,
    //   transition: Transition.rightToLeft,
    //   page: () => const OrderSuccessScreen(),
    //   // binding: OrderSuccessBinding(),
    // ),
    // GetPage(
    //   name: _Paths.dropOffLocation,
    //   transition: Transition.rightToLeft,
    //   page: () => const DropOffLocation(),
    //   binding: DropOffLocationBinding(),
    // ),
    // GetPage(
    //   name: _Paths.selectServices,
    //   transition: Transition.rightToLeft,
    //   page: () => SelectServices(),
    //   binding: SelectServicesBinding(),
    // ),
    // GetPage(
    //   name: _Paths.additionalInfo,
    //   transition: Transition.rightToLeft,
    //   page: () => AdditionalInfoScree(),
    //   binding: AdditionalInfoBinding(),
    // ),
    // GetPage(
    //   name: _Paths.paymentInformation,
    //   transition: Transition.rightToLeft,
    //   page: () => const PaymentInFormation(),
    //   binding: PaymentInformationBinding(),
    // ),
    // GetPage(
    //   name: _Paths.orderSummary,
    //   transition: Transition.rightToLeft,
    //   page: () => OrderSummary(),
    //   binding: OrderSummaryBinding(),
    // ),
    // GetPage(
    //   name: _Paths.enterPickupLocation,
    //   transition: Transition.rightToLeft,
    //   page: () => EnterPickupLocation(),
    //   binding: EnterPickupLocationBinding(),
    // ),
    // GetPage(
    //   name: _Paths.scheduledOrderDetail,
    //   transition: Transition.rightToLeft,
    //   page: () => ScheduledOrderDetail(),
    //   binding: ScheduledOrderBinding(),
    // ),
    // GetPage(
    //   name: _Paths.packagesOrderDetail,
    //   transition: Transition.rightToLeft,
    //   page: () => PackagesOrderDetail(),
    //   binding: PackagesOrderBinding(),
    // ),
    // GetPage(
    //   name: _Paths.myCart,
    //   transition: Transition.rightToLeft,
    //   page: () => MyCartScreen(),
    //   binding: CartBinding(),
    // ),
    // GetPage(
    //   name: _Paths.trackPackagesOrder,
    //   transition: Transition.rightToLeft,
    //   page: () => const TrackPackagesOrder(),
    //   binding: TrackPackagesOrderBinding(),
    // ),
    // GetPage(
    //   name: _Paths.addressScreen,
    //   transition: Transition.rightToLeft,
    //   page: () => AddressScreen(),
    //   binding: AddressBinding(),
    // ),
    // GetPage(
    //   name: _Paths.addAddressScreen,
    //   transition: Transition.rightToLeft,
    //   page: () => AddAddress(),
    //   binding: AddAddressBinding(),
    // ),
    // GetPage(
    //   name: _Paths.personalInfo,
    //   transition: Transition.rightToLeft,
    //   page: () => PersonalInfo(),
    //   binding: PersonalInfoBinding(),
    // ),
    // GetPage(
    //   name: _Paths.notificationScreen,
    //   transition: Transition.rightToLeft,
    //   page: () => const NotificationScreen(),
    //   binding: NotificationBinding(),
    // ),
    // GetPage(
    //   name: _Paths.restaurantDetailsScreen,
    //   transition: Transition.rightToLeft,
    //   page: () => const RestaurantDetailScreen(),
    //   binding: RestaurantDetailsBinding(),
    // ),
    // GetPage(
    //   name: _Paths.pickupLocationScreen,
    //   transition: Transition.rightToLeft,
    //   page: () => const PickupLocationScreen(),
    //   binding: PickupLocationBinding(),
    // ),
    // GetPage(
    //   name: _Paths.productDetailScreen,
    //   transition: Transition.rightToLeft,
    //   page: () =>  ProductDetailScreen(),
    //   binding: ProductDetailsBinding(),
    // ),
    // GetPage(
    //   name: _Paths.searchRestaurantsScreen,
    //   transition: Transition.rightToLeft,
    //   page: () => SearchRestaurantsScreen(),
    //   binding: SearchRestaurantBinding(),
    // ),
    // GetPage(
    //   name: _Paths.orderDetailScreen,
    //   transition: Transition.rightToLeft,
    //   page: () => OrderDetailScreen(),
    //   binding: OrderDetailBinding(),
    // ),
    // GetPage(
    //   name: _Paths.vouchersView,
    //   transition: Transition.rightToLeft,
    //   page: () => const VouchersView(),
    //   binding: VouchersBinding(),
    // ),
    // GetPage(
    //   name: _Paths.foodDeliveryMain,
    //   transition: Transition.rightToLeft,
    //   page: () => const FoodDeliveryMain(),
    //   binding: FoodDeliveryBinding(),
    // ),
  ];
}
