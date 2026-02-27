// ignore_for_file: constant_identifier_names

class ApiConstant {
  static const String baseUrl = 'https://admin.cruzcoservices.com/api';
  // static const String baseUrl = 'https://klozaa.com/api';
  //'https://lunchbox.foodage.us/api';
  // "https://lunchbox.foodageapp.com/api";
  // static const String baseUrl = "https://panel.truckdropp.com/api";
  // static const String imageBaseUrl = 'imageBaseUrl';
  static const imageBaseUrl = "https://admin.cruzcoservices.com/";

  static const driverImageBaseUrl =
      "https://lunchbox.foodageapp.com/images/driver_images/";


// cruz app

  static const String vehcleList = "/vehicle_list";
  static const String notificationList = "/notification_list";
  static const String seenNotification = "/seen_notification";
  static const String seeanAll = "/seen_notification";



































  //auth apis
  static const String parisTimeString = "Europe/Paris";
  static const String logout_url = "/user/logout";
  static const String login_url = "/login";
  static const String register_url = "/sign-up";
  static const String social_login_url = "/social-login";
  static const String update_profile_url = "/update_user_profile";
  static const String email_verification = "/email_verification";
  static const String email_validation = "/email_validation";
  static const String password_reset = "/password_reset";
  static const String update_password = "/forgot-password";
  static const String subscriptionDetail = "/subscription_detail";
  static const String categoryList = "/category_list";


  static const String delete_account_url = "/delete_account";
 
  //Payment cards
  static const String delete_card_url = "/delete-card";
  static const String save_card_url = "/add_stripe_card";
  // static const String subscription_plan_list = "/subscription_list";
  static const String subs = '/subscription_list';

  // static const String subscriptionPlanListst";

  static const String cards_list_url = "/card_list";
  static const String set_default_cards_url = "/set-default-card";
  static const String get_default_cards_url = "/get-default-card";

  //Addresses
  static const String get_user_address = "/get_address";
  static const String add_user_address = "/add_user_address";
  static const String delete_user_address = "/delete_address";
  static const String update_user_address = "/update_address";
  // static const String categoryList = "/category_list";
  static const String categoryDetail = "/category_detail";
  static const String subCategoryDetail = "/subcategory_detail";


  static const String category_detail = "/category_detail";
  static const String category_products = "/category_products";

  static const String search_api = "/search_product";
  static const String user_exists = "/check_user_exist";


  //Home data
  static const String home_data_url = "/home_data";
  static const String restaurant_detail_url = "/restaurant_detail";
  static const String product_detail_url = "/product_detail";
  static const String send_otp = "/send-otp";
  static const String add_to_cart_url = "/add_to_cart";
  static const String show_cart_details_url = "/show_cart_details";
  static const String delete_previous_cart = "/delete_previous_cart";
  static const String delete_cart_product_url = "/delete_cart_product";
  static const String update_cart_details_url = "/update_cart_details";
  static const String submit_request_url = "/submit_request";
  static const String place_order_url = "/place_order";
  static const String placing_order_url = "/place_orders";

  static const String re_order_url = "/reorder";
  static const String user_orders_url = "/user_orders";
  static const String searchOrder= "/search_order";

  static const String search_restaurant_url = "/search_restaurant";
  static const String product_search_by_keyword = "/product_search_by_keyword";

  static const String search_restaurant_cat_url = "/restaurants_with_category";
  static const String track_orders_url = "/track_order";
  static const String user_home_url = "/user_home";
  static const String driver_rating_url = "/driver_rating";
  static const String filter_api = "/search_filter_restaurant";

  // static const String currency_sign = "EGP";

  //Delivery
  static const String get_vehicle_url = "/get_vehicle";
  static const String get_service_details_url = "/get_service_details";
  static const String user_get_request_url = "/user_get_request";
  static const String get_ride_details = "/get_ride_details";
  static const String cancel_request_by_user = "/cancel_request_by_user";

  //Vouchers
  static const String get_voucher_url = "/get_voucher?restaurant_id=";
  static const String check_vouch_url = "/check_voucher";
  static const String my_voucher_url = "/my_voucher";
}

class ConstantsData {
  static String playStoreLink = 'playStoreLink';
  static String appStoreLink = 'appStoreLink';
}
