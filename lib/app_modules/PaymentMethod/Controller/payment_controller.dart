// // ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings, non_constant_identifier_names

// import 'package:get/get.dart';
// import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
// import 'package:truck_dropp/data/data_sources/logged_in_user_data.dart';

// import '../../../data/data_sources/remote/api_manager.dart';
// import '../../cart/Model/subscription_plan.dart';
// import '../../cart/view/subscription_detail.dart';
// import '../Model/cards_list_model.dart';

// class PaymentController extends GetxController {
//   var isLoading = false.obs;
//   // Controller variable
//   RxString selectedDay = 'today'.obs;

//   // final providerDetailsController = Get.put(ProviderDetailsController());
//   // static const String base_url = 'https://admin.takehair-app.com/api';
//   // static const String bearerToken =
//   //     'Bearer 3504|UYvY2QNkRjESiRXxFX1LRARnyDGbePctu2EyQHfr';

//   Future<bool> createCustomerCard({
//     String card_no = '',
//     String exp_month = '',
//     String exp_year = '',
//     String cvc = '',
//     String card_holder_name = '',
//   }) async {
//     try {
//       isLoading(true);
//       var response = await ApiManager().requestAPi(
//           // baseUrl: base_url,
//           ApiConstant.save_card_url,
//           // bearerToken: bearerToken,
//           data: {
//             'card_no': card_no,
//             'exp_month': exp_month,
//             'exp_year': exp_year,
//             'cvc': cvc,
//             'card_holder_name': card_holder_name,
//             'user_id': LoggedInUserData.instance.userData!.id.toString(),
//           });
//       debugPrint("AddUserAddress API response: $response");
//       var jsonData = jsonDecode(response);
//       if (jsonData['status'] == 200) {
//         // customerSavedCardsList.clear();
//         var modelData = userCardsListResponseFromJson(response);
//         customerSavedCardsList.value = modelData.data;
//         Get.back();
//         appToastView(title: jsonData['message']);
//         isLoading(false);
//         return true;
//       } else {
//         appToastView(title: jsonData['message']);
//         // appToastView(title: 'errorAccure'.tr);
//         print('function goes to error');
//         isLoading(false);
//         return false;
//       }
//     } catch (e) {
//       debugPrint("---------Catch AddUserAddress--------${e.toString()}");
//       isLoading(false);
//       return false;
//     }
//   }

//   var customerSavedCardsList = <CustomerCard>[].obs;

//   // Future<void> subscriptionList() async {
//   //   try {
//   //     // isLoading(true);
//   //     print('****************getSubscriptionPlanList**********************');
//   //     var response = await ApiManager().requestAPi(
//   //         // baseUrl: base_url,
//   //         ApiConstant.subs,
//   //         //    ApiConstant.subscription_list,
//   //         method: APIMethod.get
//   //         // bearerToken: bearerToken,
//   //         // data: {
//   //         //   'user_id': LoggedInUserData.instance.userData!.id.toString(),
//   //         // },
//   //         );
//   //     var jsonData = jsonDecode(response);

//   //     print(jsonData);
//   //     if (jsonData['status'] == 200) {
//   //       // var modelData = userCardsListResponseFromJson(response);
//   //       // // customerSavedCardsList.clear();

//   //       // customerSavedCardsList.value = modelData.data;
//   //       // if (modelData.data.length == 1) {
//   //       // } else {
//   //       //   for (var data in modelData.data) {
//   //       //     if (data.defaultCard == '1') {}
//   //       //   }
//   //       // }
//   //       // isLoading(false);
//   //     } else {
//   //       // print('function goes to error');
//   //       // appToastView(title: jsonData['message']);
//   //       // isLoading(false);
//   //     }

//   //     update();
//   //     print('**************************************');
//   //   } catch (e) {
//   //     isLoading(false);
//   //     print('error accure $e');
//   //   }
//   // }
//   RxList<Subscription> subscriptionListData = <Subscription>[].obs;
//   // RxBool isLoading = false.obs;

//   Future<void> subscriptionList() async {
//     try {
//       isLoading(true);
//       print('****************getSubscriptionPlanList**********************');

//       var response = await ApiManager().requestAPi(
//         ApiConstant.subs,
//         method: APIMethod.get,
//       );

//       var jsonData = jsonDecode(response);

//       print(jsonData);
//       if (jsonData['status'] == 200) {
//         final result = (jsonData['subscription'] as List)
//             .map((e) => Subscription.fromJson(e))
//             .toList();

//         subscriptionListData.value = result;
//       } else {
//         print('API Error: ${jsonData['message']}');
//       }
//     } catch (e) {
//       print('error occurred: $e');
//     } finally {
//       isLoading(false);
//       update();
//     }
//   }
//   Rx<SubscriptionDetail?> selectedSubscriptionDetail =
//       Rx<SubscriptionDetail?>(null);

//   Future<void> getSubscriptionDetail(int id) async {
//     try {
//       isLoading(true);
//       print('Fetching detail for subscription ID: $id');

//       final response = await ApiManager().requestAPi(
//         "${ApiConstant.subscriptionDetail}/$id",
//         method: APIMethod.get,
//       );

//       final jsonData = jsonDecode(response);

//       if (jsonData['status'] == 200) {
//         final dataList = jsonData['subscription_detail'] as List;

//         if (dataList.isNotEmpty) {
//           final detail = SubscriptionDetail.fromJson(dataList.first);

//           // Store in observable
//           selectedSubscriptionDetail.value = detail;

//           // Optionally navigate to detail screen
//           Get.to(() => SubscriptionDetailScreen());
//         }
//       } else {
//         print('API Error: ${jsonData['message']}');
//       }
//     } catch (e) {
//       print('Detail fetch error: $e');
//     } finally {
//       isLoading(false);
//       update();
//     }
//   }

//   var isSubscriptionDetailLoading = false.obs;

//   // getCustomerCardsList() async {
//   //   try {
//   //     isLoading(true);
//   //     print('****************getCustomerCardsList**********************');
//   //     var response = await ApiManager().requestAPi(
//   //       // baseUrl: base_url,
//   //       ApiConstant.cards_list_url,
//   //       // bearerToken: bearerToken,
//   //       data: {
//   //         'user_id': LoggedInUserData.instance.userData!.id.toString(),
//   //       },
//   //     );
//   //     var jsonData = jsonDecode(response);

//   //     print(jsonData);
//   //     if (jsonData['status'] == 200) {
//   //       var modelData = userCardsListResponseFromJson(response);
//   //       // customerSavedCardsList.clear();

//   //       customerSavedCardsList.value = modelData.data;
//   //       if (modelData.data.length == 1) {
//   //       } else {
//   //         for (var data in modelData.data) {
//   //           if (data.defaultCard == '1') {}
//   //         }
//   //       }
//   //       isLoading(false);
//   //     } else {
//   //       print('function goes to error');
//   //       appToastView(title: jsonData['message']);
//   //       isLoading(false);
//   //     }

//   //     update();
//   //     print('**************************************');
//   //   } catch (e) {
//   //     isLoading(false);
//   //     print('error accure $e');
//   //   }
//   // }

//   deleteCustomerCard(var cardId) async {
//     debugPrint("delete card");

//     try {
//       isLoading(true);
//       var response = await ApiManager().requestAPi(
//           // baseUrl: base_url,
//           ApiConstant.delete_card_url,
//           // bearerToken: bearerToken,
//           data: {
//             'payment_id': cardId,
//             'user_id': LoggedInUserData.instance.userData!.id.toString(),
//           });
//       debugPrint("AddUserAddress API response: $response");
//       var jsonData = jsonDecode(response);
//       if (jsonData['status'] == 200) {
//         appToastView(title: jsonData['message']);
//         var modelData = userCardsListResponseFromJson(response);
//         customerSavedCardsList.value = modelData.data;

//         isLoading(false);
//       } else {
//         appToastView(title: jsonData['message']);
//         isLoading(false);
//       }
//     } catch (e) {
//       debugPrint("---------Catch AddUserAddress--------${e.toString()}");
//       isLoading(false);
//     }
//   }

//   setDefauldCard(CustomerCard paymentData) async {
//     isLoading(true);

//     try {
//       print('**************************************');
//       var response = await ApiManager().requestAPi(
//         // baseUrl: base_url,
//         ApiConstant.set_default_cards_url,
//         // bearerToken: bearerToken,
//         data: {
//           'payment_id': paymentData.paymentId.toString(),
//           'user_id': LoggedInUserData.instance.userData!.id.toString(),
//         },
//       );
//       var jsonData = jsonDecode(response);
//       print(jsonData);
//       if (jsonData['status'] == 200) {
//         // GetStorage().write('savedCardId', response);
//         // // Get.offNamed('/foodcheckout');
//         // print('writing value' + GetStorage().read('savedCardId'));
//         appToastView(title: jsonData['message']);
//         for (int i = 0; i < customerSavedCardsList.length; i++) {
//           if (customerSavedCardsList[i].id == paymentData.id) {
//             customerSavedCardsList[i].defaultCard = '1';
//           } else {
//             customerSavedCardsList[i].defaultCard = '0';
//           }
//         }
//         customerSavedCardsList.refresh();
//         if (Get.arguments == 'profile') {
//         } else {
//           Get.back(result: paymentData);
//         }
//         isLoading(false);
//       } else {
//         isLoading(false);
//         print('function goes to error');
//       }
//       update();

//       print('**************************************');
//     } catch (e) {
//       isLoading(false);
//       print('error accure $e');
//     }
//   }
// }
// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings, non_constant_identifier_names

// import 'package:caddytap_user/app_modules/auth/login/Model/auth_api_response.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
// import 'package:truck_dropp/app_modules/auth/controller/auth_controller.dart';
// import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
// import 'package:truck_dropp/data/data_sources/logged_in_user_data.dart';

import '../../../data/data_sources/logged_in_user_data.dart';
import '../../../data/data_sources/remote/api_manager.dart';
import '../../../utils/app_imports/app_imports.dart';
import '../Model/cards_list_model.dart';
import 'package:http/http.dart' as http;

class PaymentController extends GetxController {
  // AuthController authController =Get.find();
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }

  var isLoading = false.obs;
  // final providerDetailsController = Get.put(ProviderDetailsController());
  // static const String base_url = 'https://admin.takehair-app.com/api';
  // static const String bearerToken =
  //     'Bearer 3504|UYvY2QNkRjESiRXxFX1LRARnyDGbePctu2EyQHfr';

  // PaymentController._privateConstructor();

  // static PaymentController get instance => _instance;

  // static final PaymentController _instance =
  //     PaymentController._privateConstructor();

  // factory PaymentController() {
  //   return _instance;
  // }

 
  static String get stripePublicKey => kDebugMode
      ? dotenv.env['STRIPE_PUBLICE_KEY_TEST'] ?? ''
      : dotenv.env['STRIPE_PUBLICE_KEY_LIVE'] ?? '';

  static String get stripeSecretKey => kDebugMode
      ? dotenv.env['STRIPE_SECRET_KEY_TEST'] ?? ''
      : dotenv.env['STRIPE_SECRET_KEY_LIVE'] ?? '';

  Future<void> initStripe() async {
    Stripe.publishableKey = stripePublicKey;
    // await Stripe.instance.applySettings();
  }

  Future<void> displayPaymentSheet(
    BuildContext context,
  ) async {
    isLoading.value = true;
    debugPrint('---- displayPaymentSheet -----');
    // debugPrint('......selected index $isBusiness');

    Map<String, dynamic> setupIntent = {};
    String? customerId;

    try {
      // Retrieve logged-in user data as an instance of UserData
      final userData = LoggedInUserData.instance.userData!;
      debugPrint('Raw user data from storage: ${userData.toJson()}');

      customerId = userData.stripeCustomerId;

      debugPrint('Customer ID: $customerId');
      if (customerId == '') {
        var customer = await createCustomerOnStripe(
            name:
                '${LoggedInUserData.instance.userData!.firstName}${LoggedInUserData.instance.userData!.lastName}',
            email: LoggedInUserData.instance.userData!.email);
        customerId = customer['id'];
      }
      setupIntent = await createSetupIntent(customerId!);

      if (setupIntent.isEmpty || !setupIntent.containsKey('client_secret')) {
        throw Exception('Failed to create SetupIntent on Stripe');
      }
      debugPrint('SetupIntent created: $setupIntent');

      // Initialize the payment sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          setupIntentClientSecret: setupIntent['client_secret'],
          merchantDisplayName: 'US',
          style: ThemeMode.dark,
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              background: Colors.white,
              primary: Colors.blue,
              componentBorder: Colors.grey,
            ),
            shapes: PaymentSheetShape(
              borderRadius: 12,
              shadow: PaymentSheetShadowParams(
                color: Colors.black,
                opacity: 0.2,
              ),
            ),
            primaryButton: PaymentSheetPrimaryButtonAppearance(
              colors: PaymentSheetPrimaryButtonTheme(),
              shapes: PaymentSheetPrimaryButtonShape(),
            ),
          ),
        ),
      );

      // Present the payment sheet
      await Stripe.instance.presentPaymentSheet();

      // Retrieve setup intent result
      final setupIntentResult = await Stripe.instance.retrieveSetupIntent(
        setupIntent['client_secret'],
      );

      final paymentMethodId = setupIntentResult.id;
      debugPrint('Payment Method ID: $paymentMethodId');

      // Attach payment method to the customer
      await attachPaymentMethodToCustomer(
        customerId,
        setupIntentResult.paymentMethodId,
      ).then((_) {
        isLoading.value = false;
        debugPrint('Payment method attached successfully');
      }).catchError((error) {
        isLoading.value = false;
        debugPrint('Failed to attach payment method: $error');
        appToastView(title: 'Failed to attach payment method');
      });
    } on StripeException catch (e) {
      isLoading.value = false;
      debugPrint("Error from Stripe: ${e.error.localizedMessage}");
      appToastView(title: 'Stripe Error: ${e.error.localizedMessage}');
    } catch (e) {
      isLoading.value = false;
      debugPrint("Unexpected error: $e");
      appToastView(title: 'An unexpected error occurred');
    }
  }

  Future<void> attachPaymentMethodToCustomer(
    String customerId,
    String paymentMethodId,
    // bool isBusiness,
  ) async {
    try {
      final attachPaymentMethodResponse = await apiService(
        endpoint: 'payment_methods/$paymentMethodId/attach',
        requestMethod: ApiServiceMethodType.post,
        requestBody: {
          'customer': customerId,
        },
      );

      var paymentId = attachPaymentMethodResponse['id'];
      debugPrint('Payment Method attached: $attachPaymentMethodResponse');

      // Save the payment method and refresh the card list
      await createCustomerCard(customerId: customerId, paymentId: paymentId);
      Future.delayed(const Duration(seconds: 3), () {
        debugPrint('Fetching all customer cards...');
        getCustomerCardsList();
      });
    } catch (e) {
      debugPrint('Error attaching payment method: $e');
      throw Exception('Failed to attach payment method');
    }
  }

  Future<Map<String, dynamic>> createSetupIntent(String customerId) async {
    final setupIntentCreationResponse = await apiService(
      requestMethod: ApiServiceMethodType.post,
      endpoint: 'setup_intents',
      requestBody: {
        'customer': customerId,
        // 'amount': (double.parse(amount.toString()) * 100).toInt(),
        'payment_method_types[]': 'card',
      },
    );
    debugPrint(
        '........................setupIntent....$setupIntentCreationResponse');
    return setupIntentCreationResponse;
  }

  Future<Map<String, dynamic>> createCustomerOnStripe({
    required String name,
    required String email,
  }) async {
    // Debug which key is actually being used for this API call
    debugPrint('Stripe createCustomerOnStripe -> STRIPE_SECRET: $stripeSecretKey');

    final customerCreationResponse = await apiService(
      endpoint: 'customers',
      requestMethod: ApiServiceMethodType.post,
      requestBody: {
        'name': name,
        'email': email,
      },
    );
    debugPrint("Customer creation response $customerCreationResponse");
    return customerCreationResponse;
  }

  // Future createCustomerOnStripe() async {
  //   try {
  //     var dataRaw = storageBox.read(StorageConstants.loggedInData);

  //     // Ensure proper parsing of storage data
  //     // late Map<String, dynamic> data;
  //     // if (dataRaw is String) {
  //     //   data = jsonDecode(dataRaw) as Map<String, dynamic>;
  //     // } else if (dataRaw is Map<String, dynamic>) {
  //     //   data = dataRaw;
  //     // } else {
  //     //   throw Exception('Unexpected data format in storage');
  //     // }

  //     final customerCreationResponse = await apiService(
  //       endpoint: 'customers',
  //       requestMethod: ApiServiceMethodType.post,
  //       requestBody: {
  //         'name': dataRaw['user']['first_name'] ?? '',
  //         'email': dataRaw['user']['email'] ?? '',
  //       },
  //     );

  //     debugPrint('Customer creation response: $customerCreationResponse');
  //     return customerCreationResponse;
  //   } catch (e) {
  //     debugPrint('Error creating customer: $e');
  //     throw Exception('Failed to create customer on Stripe');
  //   }
  // }

  Future<bool> createCustomerCard({
    // String card_no = '',
    // String exp_month = '',
    // String exp_year = '',
    // String cvc = '',
    // String card_holder_name = '',
    String customerId = '',
    String paymentId = '',
  }) async {
    try {
      isLoading(true);
      var response = await ApiManager().requestAPi(
          // baseUrl: base_url,
          ApiConstant.save_card_url,
          // bearerToken: bearerToken,
          data: {
            // 'card_no': card_no,
            // 'exp_month': exp_month,
            // 'exp_year': exp_year,
            // 'cvc': cvc,
            // 'card_holder_name': card_holder_name,
            // 'id': LoggedInUserData.instance.userData!.id.toString(),
            'customer_id': customerId,
            'payment_method_id': paymentId
          });
      debugPrint("AddUserAddress API response: $response");
      var jsonData = jsonDecode(response);
      if (jsonData['status'] == 200) {
        // customerSavedCardsList.clear();
        //  var modelData = userCardsListResponseFromJson(response);
        // customerSavedCardsList.value = modelData.data;
        //    Get.back();
        appToastView(title: jsonData['message']);
        isLoading(false);
        return true;
      } else {
        appToastView(title: jsonData['message']);
        // appToastView(title: 'errorAccure'.tr);
        print('function goes to error');
        isLoading(false);
        return false;
      }
    } catch (e) {
      debugPrint("---------Catch AddUserAddress--------${e.toString()}");
      isLoading(false);
      return false;
    }
  }

  var customerSavedCardsList = <UserCard>[].obs;
  final RxInt selectedCardId = RxInt(0);
  Rx<UserCard?> selectedCardData = Rx<UserCard?>(null);
  var isCardLoading = false.obs;

  void setDefaultCard(int cardId) async {
    if (selectedCardId.value == cardId) return;

    try {
      isCardLoading(true);
      var response = await ApiManager().requestAPi(
        '${ApiConstant.set_default_cards_url}/$cardId',
        method: APIMethod.get,
      );

      var json = jsonDecode(response);
      if (json['status_code'] == 200) {
        // appToastView(title: "Card set as default".tr);

        // ✅ Just update selectedCardId, no need to parse 'data'
        selectedCardId.value = cardId;

        // ✅ Also update card list so UI reflects the change
        for (var card in customerSavedCardsList) {
          card.defaultCard = card.id == cardId ? 1 : 0;
          if (card.id == cardId) {
            selectedCard.value = card; // ✅ set selected card
          }
        }

        Get.back();
      } else {
        // appToastView(title: json['message']);
      }
    } catch (e) {
      //    appToastView(title: "Failed to set default card");
      debugPrint('Error setting default card: $e');
    } finally {
      isCardLoading(false);
    }
  }

  getCustomerCardsList() async {
    try {
      isCardLoading(true);
      print('****************getCustomerCardsList**********************');
      var response = await ApiManager().requestAPi(
          // baseUrl: base_url,
          ApiConstant.cards_list_url,
          method: APIMethod.get
          // bearerToken: bearerToken,
          // data: {
          //   'user_id': LoggedInUserData.instance.userData!.id.toString(),
          // },
          );
      var jsonData = jsonDecode(response);

      print(jsonData);
      if (jsonData['status_code'] == 200) {
        var modelData = userCardListResponseFromJson(response);
        // customerSavedCardsList.clear();
        debugPrint('....................get all cards');
        customerSavedCardsList.value = modelData.data;
        if (modelData.data.length == 1) {
        } else {
          for (var data in modelData.data) {
            if (data.defaultCard == '1') {
              selectedCardData.value = data;
            }
          }
        }
        isCardLoading(false);
      } else {
        print('function goes to error');
        appToastView(title: jsonData['message']);
        isCardLoading(false);
      }

      update();
      print('**************************************');
    } catch (e) {
      isCardLoading(false);
      print('error accure $e');
    }
  }

  deleteCustomerCard(var cardId) async {
    debugPrint("delete card");

    try {
      isLoading(true);
      var response = await ApiManager().requestAPi(
          // baseUrl: base_url,
          '${ApiConstant.delete_card_url}/$cardId',
          method: APIMethod.get
          // bearerToken: bearerToken,

          // data: {
          //   'payment_id': cardId,
          //   'user_id': LoggedInUserData.instance.userData!.id.toString(),
          // }
          );
      debugPrint("AddUserAddress API response: $response");
      var jsonData = jsonDecode(response);
      if (jsonData['status_code'] == 200) {
        appToastView(title: jsonData['message']);
        // var modelData = userCardsListResponseFromJson(response);
        //  customerSavedCardsList.value = modelData.data;

        isLoading(false);
      } else {
        appToastView(title: jsonData['message']);
        isLoading(false);
      }
    } catch (e) {
      debugPrint("---------Catch AddUserAddress--------${e.toString()}");
      isLoading(false);
    }
  }

  // setDefauldCard(UserCard paymentData) async {
  //   isLoading(true);

  //   try {
  //     print('**************************************');
  //     var response = await ApiManager().requestAPi(
  //       // baseUrl: base_url,
  //       ApiConstant.set_default_cards_url,
  //       // bearerToken: bearerToken,
  //       data: {
  //         'payment_id': paymentData.paymentId.toString(),
  //         'user_id': LoggedInUserData.instance.userData!.id.toString(),
  //       },
  //     );
  //     var jsonData = jsonDecode(response);
  //     print(jsonData);
  //     if (jsonData['status'] == 200) {
  //       // GetStorage().write('savedCardId', response);
  //       // // Get.offNamed('/foodcheckout');
  //       // print('writing value' + GetStorage().read('savedCardId'));
  //       appToastView(title: jsonData['message']);
  //       for (int i = 0; i < customerSavedCardsList.length; i++) {
  //         if (customerSavedCardsList[i].id == paymentData.id) {
  //           // customerSavedCardsList[i].defaultCard = '1';
  //         } else {
  //           //   customerSavedCardsList[i].defaultCard = '0';
  //         }
  //       }
  //       customerSavedCardsList.refresh();
  //       if (Get.arguments == 'profile') {
  //       } else {
  //         //    Get.back(result: paymentData);
  //       }
  //       isLoading(false);
  //     } else {
  //       isLoading(false);
  //       print('function goes to error');
  //     }
  //     update();

  //     print('**************************************');
  //   } catch (e) {
  //     isLoading(false);
  //     print('error accure $e');
  //   }
  // }
  Rx<UserCard?> selectedCard = Rx<UserCard?>(null);
  getDefauldCard() async {
    isLoading(true);

    try {
      print('**************************************');
      var response = await ApiManager().requestAPi(
        ApiConstant.get_default_cards_url,
        method: APIMethod.get,
      );
      var jsonData = jsonDecode(response);
      print(jsonData);

      if (jsonData['status_code'] == 200) {
        // ✅ Proper parsing of JSON to UserCard object
        selectedCard.value = UserCard.fromJson(jsonData['data']);

        // appToastView(title: jsonData['message']);
        isLoading(false);
      } else {
        isLoading(false);
        print('function goes to error');
      }
      update();
      print('**************************************');
    } catch (e) {
      isLoading(false);
      print('error accure $e');
    }
  }

  var baseUrl = 'https://api.stripe.com/v1';
  var requestHeaders = {
    'Content-Type': 'application/x-www-form-urlencoded',
    'Authorization': 'Bearer $stripeSecretKey',
  };

  apiService({
    required ApiServiceMethodType requestMethod,
    required String endpoint,
    Map<String, dynamic>? requestBody,
  }) async {
    final requestUrl = '$baseUrl/$endpoint';

    // Log which Authorization header (and thus which key) is being sent to Stripe
    debugPrint(
        'Stripe apiService -> URL: $requestUrl, Authorization: ${requestHeaders['Authorization']}');

    // +++++++++++++++++
    // ++ GET REQUEST ++
    // +++++++++++++++++

    if (requestMethod == ApiServiceMethodType.get) {
      try {
        final requestResponse = await http.get(
          Uri.parse(requestUrl),
          headers: requestHeaders,
        );

        if (requestResponse.statusCode == 200) {
          return json.decode(requestResponse.body);
        }
      } catch (err) {
        debugPrint("Error: $err");
      }
    }

    if (requestMethod == ApiServiceMethodType.delete) {
      try {
        final requestResponse = await http.delete(
          Uri.parse(requestUrl),
          headers: requestHeaders,
        );

        if (requestResponse.statusCode == 200) {
          return json.decode(requestResponse.body);
        }
      } catch (err) {
        debugPrint("Error: $err");
      }
    }

    // ++++++++++++++++++
    // ++ POST REQUEST ++
    // ++++++++++++++++++
    try {
      final requestResponse = await http.post(
        Uri.parse(requestUrl),
        headers: requestHeaders,
        body: requestBody,
      );

      return json.decode(requestResponse.body);
    } catch (err) {
      debugPrint("Error: $err");
    }

    return null;
  }
}

enum ApiServiceMethodType {
  get,
  post,
  delete,
}
