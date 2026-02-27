import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:truck_dropp/app_modules/address/controller/address_controller.dart';
import 'package:truck_dropp/app_modules/auth/forgot_password/view/new_password.dart';
import 'package:truck_dropp/app_modules/auth/login/Model/auth_api_response.dart';
// import 'package:truck_dropp/app_modules/food_delivery_module/view/food_delivery_main.dart';

import '../../../data/data_sources/logged_in_user_data.dart';
import '../../../data/data_sources/remote/api_manager.dart';
import '../../../utils/app_imports/app_imports.dart';
// import '../../PaymentMethod/Controller/payment_controller.dart';
// import '../../bottom_bar/bottom_bar.dart';
import '../../PaymentMethod/Controller/payment_controller.dart';
import '../../bottom_navigation_bar/bottom_navigation_bar.dart';
import '../../cruz_home/cruz_home.dart';
import '../forgot_password/view/email_otp.dart';

class AuthController extends GetxController {
  var controoller = Get.put(PaymentController());
  @override
  void onInit() {
    refresh();
    super.onInit();
  }

  var isFromLogin = true.obs;

  @override
  void dispose() {
    debugPrint('auth dispose called');
    routingFromOtp(false);
    if (timer != null && timer!.isActive) {
      timer!.cancel();
    }
    super.dispose();
  }

  var enterPhoneController = TextEditingController();
  var pinPutController = TextEditingController();
  PhoneNumber number = PhoneNumber(isoCode: 'us');
  var userPhone = ''.obs;

  updateUserPhone(String phone) {
    userPhone.value = phone;
    update();
  }

  var obscureText = false.obs;
  var obscureTextConf = false.obs;
  updateObsecure() {
    obscureText.value = !obscureText.value;
    update();
  }

  updateObsecureConfirmPassword() {
    obscureTextConf.value = !obscureTextConf.value;
    update();
  }

  TextEditingController firsNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  var isLoading = false.obs;
  var isGoogleLoading = false.obs;
  var selectedGender = 'Male'.obs;

  registerUser() async {
    debugPrint("Before Registeration 1");
    if (firsNameController.text.trim().isEmpty ||
        lastNameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty ||
        confirmPasswordController.text.trim().isEmpty ||
        userPhone.value == '') {
      appToastView(title: 'allFieldsReq'.tr);
    } else if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      debugPrint("Before Registeration 3");
      appToastView(title: 'enter_same_conf_pass'.tr);
    } else if (!GetUtils.isEmail(emailController.text.trim())) {
      debugPrint("Before Registeration 3");
      appToastView(title: "enterValidEmail".tr);
    } else {
      var customerID = await createCustomerApiRequest(
          '${firsNameController.text}${lastNameController.text}',
          emailController.text);
      //   try {
      debugPrint("Before Registeration 4");
      isLoading(true);
      var fcmToken = await FirebaseMessaging.instance.getToken();
      var response =
          await ApiManager().requestAPi(ApiConstant.register_url, data: {
        'first_name': firsNameController.text.trim(),
        'last_name': lastNameController.text.trim(),
        'phone': userPhone.value,
        'email': emailController.text.trim(),
        'password': passwordController.text,
        // "gender": selectedGender.value,
        'stripe_customer_id': customerID,
        'type': 'user',
        'device_token': fcmToken ?? "",
      });

      if (response != null) {
        debugPrint("Before Registeration 5");
        debugPrint("After Response:$response");
        var jsonData = jsonDecode(response.toString());
        var data = authApiResponseFromJson(response);
        if (jsonData['status_code'] == 200) {
          debugPrint("Before Registeration 6");
          debugPrint("After Response Status:${jsonData['status']}");
          storageBox.write(StorageConstants.loggedInData, jsonEncode(jsonData));
          LoggedInUserData.instance.userData = data.data;

          if (jsonData['data'] != null && jsonData['data']['token'] != null) {
            storageBox.write(
                StorageConstants.authToken, jsonData['data']['token']);
            debugPrint('Token saved: ${jsonData['data']['token']}');
          }
          // LoggedInUserData.instance.profileBaseUrl = data.data!.baseUrl;

          debugPrint(
              'register successfully ${GetStorage().read(StorageConstants.loggedInData)}');
          //  await addressController.getUsersAddress();
          if (addressController.userAddresses.isEmpty) {
            // Get.toNamed(Routes.enableLocation);
            Get.offAll(CustomBottomNavBar());
          } else {
            //   Get.to(MainBottomNavScreen());
            Get.offAll(CustomBottomNavBar());
            //  Get.offAllNamed(Routes.foodDeliveryMain);
          }
        } else {
          appToastView(title: jsonData['message'].toString());
          debugPrint("Before Registeration 7");
        }
      } else {
        isLoading(false);
        debugPrint("Before Registeration 8");
      }

      isLoading(false);
      // } catch (e) {
      //   isLoading(false);
      //   debugPrint(e.toString());
      // }
    }
  }

  createCustomerApiRequest(String name, String email) async {
    var customer = await controoller.createCustomerOnStripe(
      name: name.trim(),
      email: email.trim(),
    );
    var customerId = customer['id'];
    debugPrint('createCustomerApiRequest ---> $customerId');
    isLoading(true);
    return customerId;
  }

  var addressController = Get.put(AddressController());
  loginUser(String email) async {
    if (passwordController.text.trim().isEmpty) {
      appToastView(title: 'passwordIsRequired'.tr);
    } else {
      try {
        isLoading(true);
        var fcmToken = await FirebaseMessaging.instance.getToken();
        var response =
            await ApiManager().requestAPi(ApiConstant.login_url, data: {
          //  'phone': userPhone.value,
          'email': email,
          'password': passwordController.text,
          'device_token': fcmToken,
          'type': 'user'
        });

        if (response != null) {
          var data = authApiResponseFromJson(response);
          var jsonData = jsonDecode(response.toString());
          if (jsonData['status_code'] == 200) {
            LoggedInUserData.instance.userData = data.data!;
            //     LoggedInUserData.instance.profileBaseUrl = data.data!.baseUrl;
            if (LoggedInUserData.instance.userData!.stripeCustomerId == '') {}
            storageBox.write(
                StorageConstants.loggedInData, jsonEncode(jsonData));

            if (jsonData['data'] != null && jsonData['data']['token'] != null) {
              storageBox.write(
                  StorageConstants.authToken, jsonData['data']['token']);
              debugPrint('Token saved: ${jsonData['data']['token']}');
            }
            //    await addressController.getUsersAddress();
            if (storageBox.read(StorageConstants.loginRoutes) != null) {
              for (int i = 0; i < 4; i++) {
                Get.back();
              }
              storageBox.remove(StorageConstants.loginRoutes);
              return;
            }
            Get.offAll(CustomBottomNavBar());

            // debugPrint('LOGIN successfully ${GetStorage().read(StorageConstants.loggedInData)}');
            //
            // if (addressController.userAddresses.isEmpty) {
            //   Get.toNamed(Routes.enableLocation);
            // } else {
            //   Get.offAllNamed(Routes.foodDeliveryMain);
            // }

            //  sendOtp();
          } else {
            appToastView(title: jsonData['message'].toString());
          }
        } else {}
        isLoading(false);
      } catch (e) {
        isLoading(false);
        debugPrint(e.toString());
      }
    }
  }

  // checkUserExist() async {
  //   if (userPhone.value.trim().isEmpty) {
  //     appToastView(title: 'passwordIsRequired'.tr);
  //   } else {
  //     try {
  //       isLoading(true);

  //       var response =
  //           await ApiManager().requestAPi(ApiConstant.user_exists, data: {
  //         'phone': userPhone.value,
  //       });

  //       if (response != null) {
  //         var jsonData = jsonDecode(response.toString());
  //         if (jsonData['status_code'] == 200) {
  //           sendOtp();
  //         } else {
  //           appToastView(title: jsonData['message'].toString());
  //         }
  //       } else {}
  //       isLoading(false);
  //     } catch (e) {
  //       isLoading(false);
  //       debugPrint(e.toString());
  //     }
  //   }
  // }
  Future<void> signInWithGoogle({bool fromOtp = false}) async {
    try {
      isGoogleLoading(true);
      routingFromOtp(false);

      debugPrint('🔵 Starting Google Sign-In...');

      // CRITICAL FIX: Use CLIENT_ID (not REVERSED_CLIENT_ID) from GoogleService-Info.plist
      const String iosClientId =
          '827806415424-gje1g61rs37il0fgncoi7k9an1grspmn.apps.googleusercontent.com';

      // Initialize Google Sign-In with proper configuration
      // IMPORTANT: Add hostedDomain and clientId to prevent iOS crash
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: <String>['email'],
        // CRITICAL FOR iOS: These prevent null pointer crashes
        hostedDomain: "", // Empty string, not null
        clientId: Platform.isIOS ? iosClientId : null,
        // Ensure proper sign out behavior
        forceCodeForRefreshToken: false,
      );

      // Sign out first to ensure clean state
      try {
        await googleSignIn.signOut();
      } catch (e) {
        debugPrint('Sign out error (can be ignored): $e');
      }

      debugPrint('🔵 Triggering Google Sign-In UI...');

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      // User canceled the sign-in
      if (googleUser == null) {
        debugPrint('❌ User canceled Google Sign-In');
        isGoogleLoading(false);
        return;
      }

      debugPrint('✅ Google user selected: ${googleUser.email}');

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      debugPrint('✅ Got Google authentication tokens');
      debugPrint('ID Token: ${googleAuth.idToken?.substring(0, 20)}...');
      debugPrint(
          'Access Token: ${googleAuth.accessToken?.substring(0, 20)}...');

      // Verify tokens are present
      if (googleAuth.idToken == null || googleAuth.accessToken == null) {
        throw Exception('Failed to get authentication tokens from Google');
      }

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      debugPrint('🔵 Signing in to Firebase...');

      // Sign in to Firebase with the Google credential
      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);

      debugPrint('✅ Firebase sign-in successful');
      debugPrint('User ID: ${userCredential.user?.uid}');
      debugPrint('Email: ${userCredential.user?.email}');
      debugPrint('Display Name: ${userCredential.user?.displayName}');

      final User? user = userCredential.user;

      if (user != null) {
        // Split display name safely
        final nameParts = user.displayName?.split(' ') ?? ['', ''];
        final firstName = nameParts.isNotEmpty ? nameParts.first : '';
        final lastName =
            nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

        debugPrint('🔵 Proceeding to user social login...');

        // Call your backend API
        await userSocialLogin(
          fromOtp: fromOtp,
          firstName: firstName,
          lastName: lastName,
          email: user.email ?? '',
          phone:
              userPhone.value.isNotEmpty ? userPhone.value : user.phoneNumber,
          socialId: user.uid,
        );

        debugPrint('✅ Social login completed successfully');
      } else {
        throw Exception('User is null after Firebase sign-in');
      }

      isGoogleLoading(false);
    } on FirebaseAuthException catch (e) {
      isGoogleLoading(false);
      debugPrint('❌ FirebaseAuthException: ${e.code}');
      debugPrint('Message: ${e.message}');

      // Show user-friendly error messages
      String errorMessage = 'Google sign-in failed';
      switch (e.code) {
        case 'account-exists-with-different-credential':
          errorMessage =
              'An account already exists with a different sign-in method';
          break;
        case 'invalid-credential':
          errorMessage = 'Invalid credentials. Please try again';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Google sign-in is not enabled';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled';
          break;
        case 'user-not-found':
          errorMessage = 'No account found';
          break;
        case 'wrong-password':
          errorMessage = 'Invalid password';
          break;
        default:
          errorMessage = e.message ?? 'Google sign-in failed';
      }

      Get.snackbar(
        'Sign In Failed',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e, stackTrace) {
      isGoogleLoading(false);
      debugPrint('❌ Unexpected error during Google Sign-In: $e');
      debugPrint('Stack trace: $stackTrace');

      Get.snackbar(
        'Sign In Failed',
        'An unexpected error occurred. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
  // signInWithGoogle({bool fromOtp = false}) async {
  //   try {
  //     isGoogleLoading(true);
  //     routingFromOtp(false);
  //     // Trigger the authentication flow
  //     final GoogleSignInAccount? googleUser =
  //         await GoogleSignIn(scopes: <String>["email"]).signIn();
  //     // Obtain the auth details from the request
  //     final GoogleSignInAuthentication googleAuth =
  //         await googleUser!.authentication;
  //     // Create a new credential
  //     debugPrint('this is google id ${googleAuth.idToken}');
  //     final credential = GoogleAuthProvider.credential(
  //       accessToken: googleAuth.accessToken,
  //       idToken: googleAuth.idToken,
  //     );
  //     // Get.to(()=>CameraPermissionScreen());
  //     // Once signed in, return the UserCredential
  //     return await FirebaseAuth.instance
  //         .signInWithCredential(credential)
  //         .then((value) {
  //       debugPrint('${value.additionalUserInfo!.profile}google user info');
  //       debugPrint('${value.additionalUserInfo}');
  //       var user = FirebaseAuth.instance.currentUser;

  //       // if (user!.phoneNumber == null && userPhone == '') {
  //       //   if (storageBox.read(StorageConstants.loginRoutes) != null) {
  //       //     Get.offNamed(Routes.enterPhone, arguments: 'social');
  //       //   } else {
  //       //     Get.toNamed(Routes.enterPhone, arguments: 'social');
  //       //   }
  //       // } else {
  //       debugPrint('${user!.uid} this is my status');

  //       userSocialLogin(
  //           fromOtp: fromOtp,
  //           firstName: user.displayName!.split(' ').first,
  //           lastName: user.displayName!.split(' ').last,
  //           email: user.email.toString(),
  //           phone: userPhone.value != '' ? userPhone.value : user.phoneNumber,
  //           socialId: user.uid);
  //       // }
  //       return;
  //       //  isGoogleLoading(false);
  //     });
  //   } catch (e) {
  //     isGoogleLoading(false);
  //     debugPrint(e.toString());
  //   }
  // }

  var checkOtp = 0.obs;

  checkEmail() async {
    if (emailController.text.isEmpty) {
      appToastView(title: 'emailReq'.tr);
      return;
    }
    if (!GetUtils.isEmail(emailController.text)) {
      appToastView(title: "enterValidEmail".tr);
      return;
    }
    debugPrint('==========================Get email=========================');
    isLoading(true);
    var response = await ApiManager().requestAPi(ApiConstant.email_verification,
        data: {
          "email": emailController.text,
          "type": "user",
          "phone": userPhone.value
        });
    var jsonData = jsonDecode(response.toString());
    debugPrint('response from controller $response');
    if (response != null) {
      if (jsonData["status"] == 200) {
        checkOtp.value = jsonData["code"];
        startTimer();
        Get.to(EmailOtpView());
        isLoading(false);
        update();
      } else {
        appToastView(title: jsonData['message'].toString());
        isLoading(false);
      }
    } else {
      isLoading(false);
    }
  }

  resetPassword() async {
    debugPrint(
        '==========================Reset Password=========================');
    isLoading(true);
    var response =
        await ApiManager().requestAPi(ApiConstant.update_password, data: {
      "email": emailController.text,
      "password": passwordController.text,
      "type": "user"
    });
    var jsonData = jsonDecode(response.toString());
    debugPrint('response from controller $response');
    if (response != null) {
      if (jsonData["status_code"] == 200) {
        passwordController.clear();
        emailController.clear();
        confirmPasswordController.clear();
        for (var i = 0; i < 3; i++) {
          Get.back();
        }
        isLoading(false);
        update();
      } else {
        appToastView(title: jsonData['message'].toString());
        isLoading(false);
      }
    } else {
      isLoading(false);
    }
  }

  var emailOtp = ''.obs;

  updateEmailOtpCode(String code) {
    emailOtp.value = code;
    update();
  }

  validateEmail() async {
    debugPrint('==========================Get email=========================');
    isLoading(true);
    var response = await ApiManager().requestAPi(ApiConstant.email_validation,
        data: {"email": emailController.text, "type": "user"});
    var jsonData = jsonDecode(response.toString());
    debugPrint('response from controller $response');
    if (response != null) {
      if (jsonData["status"] == 200) {
        sendOtp();

        // if (jsonData["code"] == emailOtp.value) {
        //   isLoading(false);
        //   Get.to(NewPasswordView());
        // }
        // sendOtp();
        // Get.to(EmailOtpView());
        isLoading(false);
        update();
      } else {
        appToastView(title: jsonData['message'].toString());
        isLoading(false);
      }
    } else {
      isLoading(false);
    }
  }

  var routingFromOtp = true.obs;

  userSocialLogin(
      {String? firstName,
      String? lastName,
      String? email,
      String? phone,
      String? socialId,
      bool fromOtp = false}) async {
    debugPrint(
        '=========================start social Login=========================');
    // timer!.cancel();
    routingFromOtp(false);
    try {
      var fcmToken = await FirebaseMessaging.instance.getToken();
      var response =
          await ApiManager().requestAPi(ApiConstant.social_login_url, data: {
        'device_token': fcmToken,
        'social_id': socialId,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone': phone,
      });
      var jsonData = jsonDecode(response.toString());
      debugPrint('response in controller $jsonData');

      if (response != null) {
        var data = authApiResponseFromJson(response);

        if (jsonData['status_code'] == 400) {
          if (storageBox.read(StorageConstants.loginRoutes) != null) {
            Get.offNamed(Routes.enterPhone, arguments: 'social');
            isGoogleLoading(false);
            return;
          } else {
            Get.toNamed(Routes.enterPhone, arguments: 'social');
            isGoogleLoading(false);
            return;
          }
        }
        if (jsonData['status_code'] == 200) {
          LoggedInUserData.instance.userData = data.data!;
          //   LoggedInUserData.instance.profileBaseUrl = data.data!.baseUrl;
          userPhone.value = '';
          storageBox.write(StorageConstants.loggedInData, jsonEncode(jsonData));
          // ✅ TOKEN ALAG SE SAVE KARO - YE ADD KARO
          if (jsonData['data'] != null && jsonData['data']['token'] != null) {
            storageBox.write(
                StorageConstants.authToken, jsonData['data']['token']);
            debugPrint('Token saved: ${jsonData['data']['token']}');
          }

          // await addressController.getUsersAddress();
          if (storageBox.read(StorageConstants.loginRoutes) != null) {
            Get.back();
            storageBox.remove(StorageConstants.loginRoutes);
            isGoogleLoading(false);
            return;
          }
          if (addressController.userAddresses.isEmpty) {
            Get.offAll(CustomBottomNavBar());
            Get.toNamed(Routes.enableLocation);
            isGoogleLoading(false);
          } else {
            Get.offAll(CustomBottomNavBar());
            //   Get.offAll(const FoodDeliveryMain());
            isGoogleLoading(false);
          }
        } else {
          appToastView(title: jsonData['message'].toString());
          isGoogleLoading(false);
          if (fromOtp) {
            Get.back();
          }
          appToastView(title: jsonData['message'].toString());
        }
      }
    } catch (e) {
      isGoogleLoading(false);
      debugPrint(e.toString());
    }
  }
  // userSocialLogin(
  //     {String? firstName,
  //     String? lastName,
  //     String? email,
  //     String? phone,
  //     String? socialId,
  //     bool fromOtp = false}) async {
  //   print(
  //       '=========================start social Login=========================');
  //   try {
  //     var fcmToken = await FirebaseMessaging.instance.getToken();
  //     var response =
  //         await ApiManager().requestAPi(ApiConstant.social_login_url, data: {
  //       'device_token': fcmToken,
  //       'social_token': socialId,
  //       'first_name': firstName,
  //       'last_name': lastName,
  //       'email': email,
  //       'phone': phone,
  //       'email': email,
  //     });
  //     var jsonData = jsonDecode(response.toString());
  //
  //     if (response != null) {
  //       var data = authApiResponseFromJson(response);
  //       if (jsonData['status'] == 200) {
  //         LoggedInUserData.instance.userData = data.data!.user;
  //         LoggedInUserData.instance.productBaseUrl = data.data!.baseUrl;
  //         storageBox.write(StorageConstants.loggedInData, jsonEncode(jsonData));
  //         await addressController.getUsersAddress();
  //         if (storageBox.read(StorageConstants.loginRoutes) != null) {
  //           for (int i = 0; i < 3; i++) {
  //             Get.back();
  //           }
  //           storageBox.remove(StorageConstants.loginRoutes);
  //           return;
  //         }
  //         debugPrint(
  //             'LOGIN successfully ${GetStorage().read(StorageConstants.loggedInData)}');
  //         if (addressController.userAddresses.isEmpty) {
  //           Get.toNamed(Routes.enableLocation);
  //         } else {
  //           Get.offAllNamed(Routes.foodDeliveryMain);
  //         }
  //         isGoogleLoading(false);
  //       } else {
  //         isGoogleLoading(false);
  //         if (fromOtp) {
  //           Get.back();
  //         }
  //         appToastView(title: jsonData['message'].toString());
  //       }
  //     }
  //   } catch (e) {
  //     isGoogleLoading(false);
  //     debugPrint(e.toString());
  //   }
  // }

  /// Returns the sha256 hash of [input] in hex notation.
  // String sha256ofString(String input) {
  //   final bytes = utf8.encode(input);
  //   final digest = sha256.convert(bytes);
  //   return digest.toString();
  // }
  String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

// Your existing Firebase Auth instance
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Apple Sign In - Direct API call (Skip Firebase)
  Future<User?> loginWithApple({bool fromOtp = false}) async {
    debugPrint('🍎 Starting Apple Sign In...');
    isGoogleLoading(true);

    try {
      // Step 1: Check if Sign in with Apple is available
      final isAvailable = await SignInWithApple.isAvailable();
      if (!isAvailable) {
        debugPrint('❌ Sign in with Apple is not available on this device');
        isGoogleLoading(false);
        Get.snackbar(
          'Not Available',
          'Sign in with Apple is not available on this device',
          snackPosition: SnackPosition.BOTTOM,
        );
        return null;
      }
      debugPrint('✅ Sign in with Apple is available');

      // Step 2: Generate nonce for security (optional, can skip if not using Firebase)
      final rawNonce = generateNonce();
      final nonce = sha256ofString(rawNonce);
      debugPrint('✅ Nonce generated');

      // Step 3: Get Apple ID Credential
      debugPrint('📱 Requesting Apple ID credential...');

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      debugPrint('✅ Apple credential received');
      debugPrint(
          '   Authorization Code: ${appleCredential.authorizationCode.substring(0, min(20, appleCredential.authorizationCode.length))}...');
      debugPrint(
          '   Identity Token: ${appleCredential.identityToken?.substring(0, 20) ?? "null"}...');
      debugPrint(
          '   User ID: ${appleCredential.userIdentifier ?? "Not provided"}');
      debugPrint(
          '   Email: ${appleCredential.email ?? "Not provided (Hidden or second sign-in)"}');
      debugPrint(
          '   Given Name: ${appleCredential.givenName ?? "Not provided"}');
      debugPrint(
          '   Family Name: ${appleCredential.familyName ?? "Not provided"}');

      // Step 4: Validate the credential
      if (appleCredential.identityToken == null) {
        debugPrint('❌ Identity token is null');
        isGoogleLoading(false);
        Get.snackbar(
          'Error',
          'Failed to get identity token from Apple',
          snackPosition: SnackPosition.BOTTOM,
        );
        return null;
      }

      // Step 5: Extract user data from Apple credential
      String firstName = appleCredential.givenName ?? '';
      String lastName = appleCredential.familyName ?? '';
      String? email = appleCredential.email;
      String socialId = appleCredential.userIdentifier ?? '';

      // If name is not provided (happens on second sign-in), use fallback
      if (firstName.isEmpty && lastName.isEmpty) {
        firstName = 'Apple';
        lastName = 'User';
        debugPrint('⚠️ Using fallback name: $firstName $lastName');
      }

      debugPrint('📋 Extracted User Data:');
      debugPrint('   Email: ${email ?? "Private/Hidden"}');
      debugPrint('   First Name: $firstName');
      debugPrint('   Last Name: $lastName');
      debugPrint('   Social ID: $socialId');
      debugPrint('   Identity Token: Available');

      // Step 6: Call your backend API directly
      debugPrint('🚀 Calling backend API...');

      await userSocialLogin(
        fromOtp: fromOtp,
        firstName: firstName,
        lastName: lastName.isEmpty ? null : lastName,
        email: email, // Can be null if user hides email
        phone: userPhone.value.isNotEmpty ? userPhone.value : null,
        socialId: socialId, // Apple's unique user identifier
        // provider: 'apple', // Add this to differentiate Apple login
        // identityToken: appleCredential
        //     .identityToken, // Send token to backend for verification
        // authorizationCode: appleCredential.authorizationCode, // Optional
      );

      isGoogleLoading(false);
      debugPrint('✅ Apple Sign In completed successfully');

      // Return a mock User object or handle as needed
      // Since you're not using Firebase, you might need to adjust this
      return null; // Or create your own User model
    } on SignInWithAppleAuthorizationException catch (e) {
      isGoogleLoading(false);

      debugPrint('❌ Apple Sign In Authorization Error:');
      debugPrint('   Code: ${e.code}');
      debugPrint('   Message: ${e.message}');

      String errorMessage = 'Apple Sign In failed';

      switch (e.code) {
        case AuthorizationErrorCode.canceled:
          debugPrint('   → User canceled Apple Sign In');
          errorMessage = 'Sign in was canceled';
          break;

        case AuthorizationErrorCode.failed:
          debugPrint('   → Apple Sign In failed');
          errorMessage = 'Sign in failed. Please try again.';
          break;

        case AuthorizationErrorCode.invalidResponse:
          debugPrint('   → Invalid response from Apple');
          errorMessage = 'Invalid response from Apple';
          break;

        case AuthorizationErrorCode.notHandled:
          debugPrint('   → Apple Sign In not handled');
          errorMessage = 'Sign in not properly configured';
          break;

        case AuthorizationErrorCode.unknown:
          debugPrint('   → Unknown error (Error 1000)');
          errorMessage = 'Configuration error. Please contact support.';
          break;

        case AuthorizationErrorCode.notInteractive:
          debugPrint('   → Not interactive environment');
          errorMessage = 'Cannot sign in in this environment';
          break;
      }

      if (e.code != AuthorizationErrorCode.canceled) {
        Get.snackbar(
          'Sign In Error',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );
      }

      return null;
    } catch (e, stackTrace) {
      isGoogleLoading(false);
      debugPrint('❌ Unexpected error during Apple Sign In: $e');
      debugPrint('Stack trace: $stackTrace');

      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        snackPosition: SnackPosition.BOTTOM,
      );

      return null;
    }
  }

// Update your userSocialLogin method signature to accept these parameters:
/*
Future<void> userSocialLogin({
  required bool fromOtp,
  required String firstName,
  String? lastName,
  String? email,
  String? phone,
  required String socialId,
  required String provider, // 'apple', 'google', etc.
  String? identityToken, // For Apple
  String? authorizationCode, // For Apple
}) async {
  // Your API call here
  // Send all this data to your backend
}
*/
  // /// Fixed Apple Sign In - Works on iOS native app
  // Future<User?> loginWithApple({bool fromOtp = false}) async {
  //   debugPrint('🍎 Starting Apple Sign In...');
  //   isGoogleLoading(true);

  //   try {
  //     // Step 1: Check if Sign in with Apple is available
  //     final isAvailable = await SignInWithApple.isAvailable();
  //     if (!isAvailable) {
  //       debugPrint('❌ Sign in with Apple is not available on this device');
  //       isGoogleLoading(false);
  //       Get.snackbar(
  //         'Not Available',
  //         'Sign in with Apple is not available on this device',
  //         snackPosition: SnackPosition.BOTTOM,
  //       );
  //       return null;
  //     }
  //     debugPrint('✅ Sign in with Apple is available');

  //     // Step 2: Sign out existing Firebase session
  //     await FirebaseAuth.instance.signOut();
  //     debugPrint('✅ Firebase signed out');

  //     // Step 3: Generate nonce for security
  //     final rawNonce = generateNonce();
  //     final nonce = sha256ofString(rawNonce);
  //     debugPrint('✅ Nonce generated');

  //     // Step 4: Get Apple ID Credential
  //     debugPrint('📱 Requesting Apple ID credential...');

  //     final appleCredential = await SignInWithApple.getAppleIDCredential(
  //       scopes: [
  //         AppleIDAuthorizationScopes.email,
  //         AppleIDAuthorizationScopes.fullName,
  //       ],
  //       nonce: nonce,
  //       // No webAuthenticationOptions for native iOS
  //     );

  //     debugPrint('✅ Apple credential received');
  //     debugPrint(
  //         '   Authorization Code: ${appleCredential.authorizationCode.substring(0, min(20, appleCredential.authorizationCode.length))}...');
  //     debugPrint(
  //         '   Identity Token: ${appleCredential.identityToken?.substring(0, 20) ?? "null"}...');
  //     debugPrint(
  //         '   User ID: ${appleCredential.userIdentifier ?? "Not provided"}');
  //     debugPrint(
  //         '   Email: ${appleCredential.email ?? "Not provided (Hidden or second sign-in)"}');
  //     debugPrint(
  //         '   Given Name: ${appleCredential.givenName ?? "Not provided"}');
  //     debugPrint(
  //         '   Family Name: ${appleCredential.familyName ?? "Not provided"}');

  //     // Step 5: Validate the credential
  //     if (appleCredential.identityToken == null) {
  //       debugPrint('❌ Identity token is null');
  //       isGoogleLoading(false);
  //       Get.snackbar(
  //         'Error',
  //         'Failed to get identity token from Apple',
  //         snackPosition: SnackPosition.BOTTOM,
  //       );
  //       throw Exception('Failed to get identity token from Apple');
  //     }

  //     // Step 6: Create Firebase OAuth credential
  //     final oauthCredential = OAuthProvider("apple.com").credential(
  //       idToken: appleCredential.identityToken,
  //       rawNonce: rawNonce,
  //     );
  //     debugPrint('✅ OAuth credential created');

  //     // Step 7: Sign in to Firebase
  //     debugPrint('🔥 Signing in to Firebase...');
  //     final authResult = await _auth.signInWithCredential(oauthCredential);
  //     debugPrint('✅ Firebase sign in successful');
  //     debugPrint('   User ID: ${authResult.user?.uid}');

  //     // Step 8: Handle display name
  //     String? displayName = authResult.user?.displayName;

  //     if (displayName == null || displayName.isEmpty) {
  //       if (appleCredential.givenName != null ||
  //           appleCredential.familyName != null) {
  //         displayName = [
  //           appleCredential.givenName ?? '',
  //           appleCredential.familyName ?? '',
  //         ].where((name) => name.isNotEmpty).join(' ').trim();

  //         if (displayName.isNotEmpty) {
  //           await authResult.user?.updateDisplayName(displayName);
  //           await authResult.user?.reload();
  //           debugPrint('✅ Display name updated: $displayName');
  //         }
  //       }

  //       if (displayName == null || displayName.isEmpty) {
  //         displayName = 'Apple User';
  //         await authResult.user?.updateDisplayName(displayName);
  //         await authResult.user?.reload();
  //         debugPrint('⚠️ Using fallback display name: $displayName');
  //       }
  //     }

  //     // Step 9: Get final user data
  //     final currentUser = _auth.currentUser;
  //     if (currentUser == null) {
  //       isGoogleLoading(false);
  //       Get.snackbar(
  //         'Error',
  //         'Current user is null after sign in',
  //         snackPosition: SnackPosition.BOTTOM,
  //       );
  //       throw Exception('Current user is null after sign in');
  //     }

  //     final firstName = displayName.split(' ').first;
  //     final lastName = displayName.split(' ').length > 1
  //         ? displayName.split(' ').sublist(1).join(' ')
  //         : '';

  //     debugPrint('📋 Final User Data:');
  //     debugPrint('   Email: ${currentUser.email ?? "Private/Hidden"}');
  //     debugPrint('   Display Name: $displayName');
  //     debugPrint('   First Name: $firstName');
  //     debugPrint('   Last Name: $lastName');
  //     debugPrint('   UID: ${currentUser.uid}');

  //     // Step 10: Call your backend API
  //     await userSocialLogin(
  //       fromOtp: fromOtp,
  //       firstName: firstName,
  //       lastName: lastName.isEmpty ? null : lastName,
  //       email: currentUser.email,
  //       phone: userPhone.value.isNotEmpty
  //           ? userPhone.value
  //           : currentUser.phoneNumber,
  //       socialId: currentUser.uid,
  //     );

  //     isGoogleLoading(false);
  //     debugPrint('✅ Apple Sign In completed successfully');
  //     return currentUser;
  //   } on SignInWithAppleAuthorizationException catch (e) {
  //     isGoogleLoading(false);

  //     debugPrint('❌ Apple Sign In Authorization Error:');
  //     debugPrint('   Code: ${e.code}');
  //     debugPrint('   Message: ${e.message}');

  //     String errorMessage = 'Apple Sign In failed';

  //     switch (e.code) {
  //       case AuthorizationErrorCode.canceled:
  //         debugPrint('   → User canceled Apple Sign In');
  //         errorMessage = 'Sign in was canceled';
  //         break;

  //       case AuthorizationErrorCode.failed:
  //         debugPrint('   → Apple Sign In failed');
  //         debugPrint('   → Check: Sign in with Apple capability in Xcode');
  //         errorMessage = 'Sign in failed. Please try again.';
  //         break;

  //       case AuthorizationErrorCode.invalidResponse:
  //         debugPrint('   → Invalid response from Apple');
  //         debugPrint('   → Check: Bundle ID matches in Apple Developer Portal');
  //         errorMessage = 'Invalid response from Apple';
  //         break;

  //       case AuthorizationErrorCode.notHandled:
  //         debugPrint('   → Apple Sign In not handled');
  //         debugPrint('   → Check: App ID configuration in developer.apple.com');
  //         errorMessage = 'Sign in not properly configured';
  //         break;

  //       case AuthorizationErrorCode.unknown:
  //         debugPrint('   → Unknown error (Error 1000)');
  //         debugPrint('   → TROUBLESHOOTING STEPS:');
  //         debugPrint(
  //             '      1. ✅ Verify "Sign in with Apple" capability in Xcode');
  //         debugPrint(
  //             '      2. ✅ Verify App ID on developer.apple.com has Apple Sign In enabled');
  //         debugPrint('      3. ✅ Bundle ID matches exactly: com.app.cruzco');
  //         debugPrint('      4. ✅ Download/Refresh provisioning profile');
  //         debugPrint('      5. ✅ Clean build folder (Cmd+Shift+K) and rebuild');
  //         debugPrint('      6. ✅ Test on REAL device (not simulator)');
  //         debugPrint('      7. ✅ Check Runner.entitlements file exists');
  //         errorMessage = 'Configuration error. Please contact support.';
  //         break;

  //       case AuthorizationErrorCode.notInteractive:
  //         debugPrint('   → Not interactive environment');
  //         errorMessage = 'Cannot sign in in this environment';
  //         break;
  //     }

  //     if (e.code != AuthorizationErrorCode.canceled) {
  //       Get.snackbar(
  //         'Sign In Error',
  //         errorMessage,
  //         snackPosition: SnackPosition.BOTTOM,
  //         duration: const Duration(seconds: 3),
  //       );
  //     }

  //     return null;
  //   } on FirebaseAuthException catch (e) {
  //     isGoogleLoading(false);
  //     debugPrint('❌ Firebase Auth error: ${e.code}');
  //     debugPrint('   Message: ${e.message}');

  //     String errorMessage = 'Authentication failed';

  //     switch (e.code) {
  //       case 'account-exists-with-different-credential':
  //         debugPrint('   → Account exists with different provider');
  //         errorMessage =
  //             'This email is already registered with another sign-in method';
  //         break;

  //       case 'invalid-credential':
  //         debugPrint('   → Invalid credential from Apple');
  //         debugPrint('   → Check: Firebase Apple provider is enabled');
  //         errorMessage = 'Invalid credentials';
  //         break;

  //       case 'operation-not-allowed':
  //         debugPrint('   → Apple Sign In not enabled in Firebase Console');
  //         debugPrint(
  //             '   → Go to: Firebase Console → Authentication → Sign-in method → Apple');
  //         errorMessage = 'Apple Sign In is not enabled';
  //         break;

  //       case 'user-disabled':
  //         debugPrint('   → User account has been disabled');
  //         errorMessage = 'This account has been disabled';
  //         break;

  //       case 'user-not-found':
  //         debugPrint('   → User not found in Firebase');
  //         errorMessage = 'User not found';
  //         break;

  //       default:
  //         debugPrint('   → Unhandled error code: ${e.code}');
  //         errorMessage = e.message ?? 'Authentication failed';
  //     }

  //     Get.snackbar(
  //       'Authentication Error',
  //       errorMessage,
  //       snackPosition: SnackPosition.BOTTOM,
  //       duration: const Duration(seconds: 3),
  //     );

  //     return null;
  //   } catch (e, stackTrace) {
  //     isGoogleLoading(false);
  //     debugPrint('❌ Unexpected error during Apple Sign In: $e');
  //     debugPrint('Stack trace: $stackTrace');

  //     Get.snackbar(
  //       'Error',
  //       'An unexpected error occurred',
  //       snackPosition: SnackPosition.BOTTOM,
  //     );

  //     return null;
  //   }
  // }

  var code = ''.obs;
  var otpLoading = false.obs;
  var otpCode = ''.obs;

  updateOtpCode(String code) {
    otpCode.value = code;
    update();
  }

  // sendOtp({bool resend = false, bool isForget = false}) async {
  //   try {
  //     routingFromOtp(true);
  //     otpLoading(true);
  //     debugPrint('sending to$userPhone');
  //     // passwordController.clear();
  //     await FirebaseAuth.instance.verifyPhoneNumber(
  //       phoneNumber: userPhone.value,
  //       codeSent: (verificationId, resendToken) {
  //         startTimer();
  //         code.value = verificationId;
  //         if (resend) {
  //         } else {
  //           if (routingFromOtp.isTrue) {
  //             Get.toNamed(Routes.otpScreen, arguments: Get.arguments);
  //           }
  //         }
  //         otpLoading(false);
  //         update();
  //         appToastView(title: 'codeSent'.tr);
  //         debugPrint('code send');
  //       },
  //       verificationCompleted: (credential) {
  //         // Get.back();
  //         otpLoading(false);
  //         debugPrint('User verified');
  //       },
  //       verificationFailed: (e) {
  //         otpLoading(false);

  //         debugPrint('message code ${e.code}');
  //         if (e.code.toString() == 'invalid-phone-number') {
  //           appToastView(title: 'enter_valid_number'.tr);
  //         } else {
  //           appToastView(title: e.message.toString());
  //         }
  //         debugPrint(e.message.toString());
  //       },
  //       codeAutoRetrievalTimeout: (verificationId) {
  //         otpLoading(false);
  //         // takeHairToast(title: 'Time out');
  //       },
  //       timeout: const Duration(seconds: 60),
  //     );
  //   } catch (e) {
  //     otpLoading(false);
  //     debugPrint('otp exception ${e.toString()}');
  //   }
  // }

  Timer? timer;
  var start = 60.obs;

  updateStart(int val) {
    start.value = val;
    update();
  }

  void startTimer() {
    debugPrint('timer starts');
    const oneSec = Duration(seconds: 1);
    updateStart(60);
    timer = Timer.periodic(
      oneSec,
      (Timer timer) {
        if (start.value == 0) {
          timer.cancel();
          update();
        } else {
          start.value--;
          debugPrint('$start');
          update();
        }
      },
    );
  }

  // verifyOtp() async {
  //   debugPrint('======================= verifyOtp ==========================');
  //   PhoneAuthCredential credential = PhoneAuthProvider.credential(
  //       verificationId: code.value, smsCode: otpCode.value);
  //   try {
  //     UserCredential userCredential =
  //         await FirebaseAuth.instance.signInWithCredential(credential);
  //     if (userCredential.user != null) {
  //       timer!.cancel();
  //       debugPrint('this is Argument ${Get.arguments}');
  //       if (Get.arguments == 'social' && Get.arguments != null) {
  //         if (GetPlatform.isAndroid) {
  //           signInWithGoogle(fromOtp: true);
  //         } else if (GetPlatform.isIOS) {
  //           loginWithApple(fromOtp: true);
  //         }
  //       } else {
  //         otpCode.value = '';
  //         pinPutController.clear();
  //         if (isFromLogin.value) {
  //           // Get.toNamed(Routes.loginScreen);
  //           debugPrint("Moving from Login");
  //           debugPrint(
  //               'LOGIN successfully ${GetStorage().read(StorageConstants.loggedInData)}');

  //           if (addressController.userAddresses.isEmpty) {
  //             Get.offAll(CustomBottomNavBar());
  //           } else {
  //             // Get.to(MainBottomNavScreen());
  //             Get.offAll(CustomBottomNavBar());

  //             //   Get.offAllNamed(Routes.foodDeliveryMain);
  //           }
  //         } else {
  //           // Get.to(SignUpScreen());
  //           debugPrint("Moving from Registration");
  //           registerUser();
  //         }

  // Future<void> sendEmailOtp(String email) async {
  //   try {
  //     var response = await ApiManager()
  //         .requestAPi(ApiConstant.send_otp, data: {'email': email});

  //     debugPrint('................var Response  $response');
  //   } catch (e) {}
  // }
  var emailOtpCode = ''.obs; // Add this variable to store OTP from response

  Future<void> sendEmailOtp(String email) async {
    try {
      isLoading(true);
      var response = await ApiManager().requestAPi(ApiConstant.send_otp,
          data: {'email': email, 'type': 'user'});

      debugPrint('................var Response  $response');

      if (response != null) {
        var jsonData = jsonDecode(response.toString());
        if (jsonData['status_code'] == 200) {
          // Store the OTP from response
          emailOtpCode.value = jsonData['data'].toString();
          debugPrint('Email OTP received: ${emailOtpCode.value}');

          // Start timer for resend
          startTimer();

          // Navigate to OTP screen with 'email_signup' argument
          Get.toNamed(Routes.otpScreen, arguments: 'email_signup');

          appToastView(title: 'OTP sent to email successfully');
        } else {
          appToastView(title: jsonData['message'].toString());
        }
      }
      isLoading(false);
    } catch (e) {
      isLoading(false);
      debugPrint('Email OTP Error: ${e.toString()}');
      appToastView(title: 'Failed to send OTP');
    }
  }

  verifyOtpEmail() async {
    debugPrint(
        '======================= verifyOtpEmail ==========================');

    try {
      // Check if it's email OTP verification for signup
      if (Get.arguments == 'email_signup') {
        // Verify email OTP
        if (otpCode.value == emailOtpCode.value) {
          timer?.cancel();
          otpCode.value = '';
          pinPutController.clear();
          start.value = 0;

          debugPrint("Email OTP verified, proceeding with registration");
          // Call register API
          await registerUser();
        } else {
          appToastView(title: 'Invalid OTP. Please try again.');
        }
        return;
      }

      // Check if it's email OTP verification for forgot password
      if (Get.arguments == 'forgot_password') {
        // Verify email OTP
        if (otpCode.value == emailOtpCode.value) {
          timer?.cancel();
          otpCode.value = '';
          pinPutController.clear();
          start.value = 0;

          debugPrint(
              "Forgot Password OTP verified, navigating to reset password");
          // Navigate to new password screen
          Get.to(NewPasswordView()); // Update with your route name
          appToastView(title: 'OTP verified successfully');
        } else {
          appToastView(title: 'Invalid OTP. Please try again.');
        }
        return;
      }

      // Existing phone OTP verification logic here...
    } catch (e) {
      debugPrint('OTP Verification Error: ${e.toString()}');
      appToastView(title: 'Failed to verify OTP');
    }
  }

  var userEmail = ''.obs;
// Send OTP for forgot password
  Future<void> sendEmailOtpForForgotPassword(String email) async {
    try {
      isLoading(true);
      var response = await ApiManager().requestAPi(ApiConstant.send_otp, data: {
        'email': email,
        'type': 'user',
        'is_forget': 'true',
      });

      debugPrint('................Forgot Password OTP Response  $response');

      if (response != null) {
        var jsonData = jsonDecode(response.toString());
        if (jsonData['status_code'] == 200) {
          // Store the OTP and email
          emailOtpCode.value = jsonData['data'].toString();
          userEmail.value = email; // Store email for later use
          debugPrint('Forgot Password OTP received: ${emailOtpCode.value}');

          // Start timer for resend
          startTimer();

          // Navigate to OTP screen with 'forgot_password' argument
          Get.toNamed(Routes.otpScreen, arguments: 'forgot_password');

          appToastView(title: 'OTP sent to email successfully');
        } else {
          appToastView(title: jsonData['message'].toString());
        }
      }
      isLoading(false);
    } catch (e) {
      isLoading(false);
      debugPrint('Forgot Password OTP Error: ${e.toString()}');
      appToastView(title: 'Failed to send OTP');
    }
  }

  //         start.value = 0;
  //       }
  //     }
  //   } on FirebaseAuthException catch (ex) {
  //     debugPrint('${ex.code}code');
  //     if (ex.code.toString() == 'invalid-verification-code') {
  //       appToastView(title: 'invalid_code'.tr);
  //     } else {
  //       appToastView(title: ex.message.toString());
  //     }
  //   }
  // }
  sendOtp({bool resend = false, bool isForget = false}) async {
    try {
      routingFromOtp(true);
      otpLoading(true);
      debugPrint('sending to$userPhone');

      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: userPhone.value,
        codeSent: (verificationId, resendToken) {
          startTimer();
          code.value = verificationId;
          if (resend) {
          } else {
            if (routingFromOtp.isTrue) {
              // Pass isForget as argument to OTP screen
              Get.toNamed(Routes.otpScreen,
                  arguments: isForget ? 'forgot' : Get.arguments);
            }
          }
          otpLoading(false);
          update();
          appToastView(title: 'codeSent'.tr);
          debugPrint('code send');
        },
        verificationCompleted: (credential) {
          otpLoading(false);
          debugPrint('User verified');
        },
        verificationFailed: (e) {
          otpLoading(false);
          debugPrint('message code ${e.code}');
          if (e.code.toString() == 'invalid-phone-number') {
            appToastView(title: 'enter_valid_number'.tr);
          } else {
            appToastView(title: e.message.toString());
          }
          debugPrint(e.message.toString());
        },
        codeAutoRetrievalTimeout: (verificationId) {
          otpLoading(false);
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      otpLoading(false);
      debugPrint('otp exception ${e.toString()}');
    }
  }

  verifyOtp() async {
    debugPrint('======================= verifyOtp ==========================');
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: code.value, smsCode: otpCode.value);
    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      if (userCredential.user != null) {
        timer!.cancel();
        debugPrint('this is Argument ${Get.arguments}');

        // Check if it's from forgot password
        if (Get.arguments == 'forgot') {
          otpCode.value = '';
          pinPutController.clear();
          start.value = 0;
          Get.to(NewPasswordView());
          // Navigate to Update Password screen
          //    Get.toNamed(Routes.updatePasswordScreen); // Add your route here
        } else if (Get.arguments == 'social' && Get.arguments != null) {
          if (GetPlatform.isAndroid) {
            signInWithGoogle(fromOtp: true);
          } else if (GetPlatform.isIOS) {
            loginWithApple(fromOtp: true);
          }
        } else {
          otpCode.value = '';
          pinPutController.clear();
          if (isFromLogin.value) {
            debugPrint("Moving from Login");
            debugPrint(
                'LOGIN successfully ${GetStorage().read(StorageConstants.loggedInData)}');

            if (addressController.userAddresses.isEmpty) {
              Get.offAll(CustomBottomNavBar());
            } else {
              Get.offAll(CustomBottomNavBar());
            }
          } else {
            debugPrint("Moving from Registration");
            registerUser();
          }
          start.value = 0;
        }
      }
    } on FirebaseAuthException catch (ex) {
      debugPrint('${ex.code}code');
      if (ex.code.toString() == 'invalid-verification-code') {
        appToastView(title: 'invalid_code'.tr);
      } else {
        appToastView(title: ex.message.toString());
      }
    }
  }

  checkUserExist({bool isForgetPassword = false}) async {
    if (userPhone.value.trim().isEmpty) {
      appToastView(title: 'passwordIsRequired'.tr);
    } else {
      try {
        isLoading(true);

        var response =
            await ApiManager().requestAPi(ApiConstant.user_exists, data: {
          'phone': userPhone.value,
        });

        if (response != null) {
          var jsonData = jsonDecode(response.toString());
          if (jsonData['status_code'] == 200) {
            sendOtp(isForget: isForgetPassword);
          } else {
            appToastView(title: jsonData['message'].toString());
          }
        } else {}
        isLoading(false);
      } catch (e) {
        isLoading(false);
        debugPrint(e.toString());
      }
    }
  }
}
