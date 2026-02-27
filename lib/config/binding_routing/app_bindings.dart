import 'package:get/get.dart';


// import '../../app_modules/Vouchers/Controller/vouchers_controller.dart';
import '../../app_modules/auth/controller/auth_controller.dart';

// import '../../app_modules/google_map/controller/google_location_controller.dart';
import '../../utils/app_imports/app_imports.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashController>(
      () => SplashController(),
    );
    // Get.lazyPut<CartController>(
    //   () => CartController(),
    // );
  }
}

class IntroductionAnimationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IntroductionAnimationController>(
      () => IntroductionAnimationController(),
    );
  }
}

class MainAuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(
      () => AuthController(),
    );
  }
}

class EnterPhoneBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(
      () => AuthController(),
    );
  }
}

class OtpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(
      () => AuthController(),
    );
  }
}

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(
      () => AuthController(),
    );
  }
}

class SignUpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(
      () => AuthController(),
    );
  }
}

class EnableLocationBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<EnableLocationController>(
    //   () => EnableLocationController(),
    // );
  }
}

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<DashBoardController>(
    //   () => DashBoardController(),
    // );
  }
}



class DropOffLocationBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<DropOffLocationController>(
    //   () => DropOffLocationController(),
    // );
  }
}

class SelectServicesBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<SelectServicesController>(
    //   () => SelectServicesController(),
    // );
  }
}

class AdditionalInfoBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<AdditionalInfoController>(
    //   () => AdditionalInfoController(),
    // );
  }
}

class PaymentInformationBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<PaymentInformationController>(
    //   () => PaymentInformationController(),
    // );
  }
}

class OrderSummaryBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<SelectServicesController>(
    //   () => SelectServicesController(),
    // );
  }
}

class EnterPickupLocationBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<LocationController>(
    //   () => LocationController(),
    // );
  }
}

class ScheduledOrderBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<OrdersController>(
    //   () => OrdersController(),
    // );
  }
}

class PackagesOrderBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<OrdersController>(
    //   () => OrdersController(),
    // );
  }
}

class CartBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<MyCartController>(
    //   () => MyCartController(),
    // );
  }
}

class TrackPackagesOrderBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<OrdersController>(
    //   () => OrdersController(),
    // );
  }
}

class AddressBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<AddressController>(
    //   () => AddressController(),
    // );
  }
}

class AddAddressBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<AddressController>(
    //   () => AddressController(),
    // );
  }
}

class PersonalInfoBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<PersonalInfoController>(
    //   () => PersonalInfoController(),
    // );
  }
}

class NotificationBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<NotificationController>(
    //   () => NotificationController(),
    // );
  }
}

class RestaurantDetailsBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<RestaurantDetailsController>(
    //   () => RestaurantDetailsController(),
    // );
  }
}

class PickupLocationBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<LocationController>(
    //   () => LocationController(),
    // );
  }
}

class ProductDetailsBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<ProductDetailController>(
    //   () => ProductDetailController(),
    // );
  }
}

class SearchRestaurantBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<SearchRestController>(
    //   () => SearchRestController(),
    // );
  }
}

class OrderDetailBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<OrderDetailsController>(
    //   () => OrderDetailsController(),
    // );
  }
}

class VouchersBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<VoucherController>(
    //   () => VoucherController(),
    // );
  }
}

class FoodDeliveryBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<FoodMainController>(
    //   () => FoodMainController(),
    // );
  }
}
