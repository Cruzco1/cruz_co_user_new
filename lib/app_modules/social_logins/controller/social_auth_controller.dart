// ignore_for_file: prefer_interpolation_to_compose_strings, unnecessary_null_comparison, avoid_print, unnecessary_string_interpolations

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
// import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
import 'package:truck_dropp/data/data_sources/remote/api_manager.dart';

import '../model/social_login_user_data.dart';

class SocialAuthController extends GetxController {
  var isLoading = false.obs;

  userSocialLogin({
    String? socialType,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? socialId,
  }) async {
    print(
        '=========================start social Login=========================');
    try {
      isLoading(true);
      var fcmToken = await FirebaseMessaging.instance.getToken();
      var response = await ApiManager().requestAPi(ApiConstant.social_login_url,
          data: phone == ''
              ? {
                  'social_id':
                      socialId ?? FirebaseAuth.instance.currentUser!.uid,
                  'social_type': socialType,
                  'role': '2',
                  'fcm_token': fcmToken,
                  'first_name': firstName,
                  'last_name': lastName,
                  'email': email,
                }
              : {
                  'social_id':
                      socialId ?? FirebaseAuth.instance.currentUser!.uid,
                  // 'social_id': FirebaseAuth.instance.currentUser!.uid,
                  'social_type': socialType,
                  'role': '2',
                  'fcm_token': fcmToken,
                  'first_name': firstName,
                  'last_name': lastName,
                  'email': email,
                  'phone': phone,
                });
      var jsonData = jsonDecode(response.toString());
      print('response from controller $jsonData');
      if (response != null) {
        if (jsonData['statusCode'] == 200) {
          // Save in Local Storage
          storageBox.write(StorageConstants.loggedInData, jsonData);
          storageBox.write(StorageConstants.profileImageUrl,
              jsonData['data']['user']['profile_pic'] ?? '');
          appToastView(title: 'loginSuccess'.tr);
          Get.offAllNamed(
            Routes.dashBoard,
          );

          isLoading(false);
        } else {
          isLoading(false);
          appToastView(title: jsonData['message'].toString());
        }
      }
    } catch (e) {
      isLoading(false);
      print(e.toString());
    }
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // - Log in with Google
  Future<void> loginInWithGoogle() async {
    try {
      isLoading(true);
      final GoogleSignInAccount? googleUser =
          await GoogleSignIn(scopes: <String>["email"]).signIn();
      final GoogleSignInAuthentication googleAuth =
          await googleUser!.authentication;
      // Create a new credential
      print('this is google id ${googleAuth.idToken}');
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await FirebaseAuth.instance
          .signInWithCredential(credential)
          .then((value) {
        print(
            value.additionalUserInfo!.profile.toString() + 'google user info');
        print('${value.additionalUserInfo}');
        var user = FirebaseAuth.instance.currentUser;
        if (value != null) {
          userSocialLogin(
              firstName: user!.displayName!.split(' ').first,
              lastName: user.displayName!.split(' ').last,
              socialType: '3',
              email: user.email.toString(),
              phone: user.phoneNumber ?? '');
        } else {
          print('value $value');
        }
        isLoading(false);
      });
    } on FirebaseAuthException catch (e) {
      appToastView(title: e.message.toString());
    } catch (e) {
      isLoading(false);

      print(e.toString());
    }
  }

  Future<void> signOutId() async {
    try {
      await FirebaseAuth.instance.signOut().then((value) {});
    } catch (e) {}
  }

  signOut() {
    FirebaseAuth.instance.signOut().then((value) {});
  }

  // - Log in with Apple

  late final FirebaseAuth? _firebaseAuth;

  AuthenticationProvider(_firebaseAuth) {
    // TODO: implement AuthenticationProvider
    throw UnimplementedError();
  }

  Stream<User?> get authStateChanges => _firebaseAuth!.authStateChanges();

  /// Returns the sha256 hash of [input] in hex notation.
  String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<User?> loginWithApple() async {
    print('loginWithApple');
    FirebaseAuth.instance.signOut().then((value) async {
      // To prevent replay attacks with the credential returned from Apple, we
      // include a nonce in the credential request. When signing in in with
      // Firebase, the nonce in the id token returned by Apple, is expected to
      // match the sha256 hash of `rawNonce`.
      final rawNonce = generateNonce();
      final nonce = sha256ofString(rawNonce);

      try {
        // Request credential for the currently signed in Apple account.
        final appleCredential = await SignInWithApple.getAppleIDCredential(
          scopes: [
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
          nonce: nonce,
        );

        if (kDebugMode) {
          print('kDebugMode: ' + appleCredential.authorizationCode);
        }

        // Create an `OAuthCredential` from the credential returned by Apple.
        final oauthCredential = OAuthProvider("apple.com").credential(
          idToken: appleCredential.identityToken,
          rawNonce: rawNonce,
        );

        // Sign in the user with Firebase. If the nonce we generated earlier does
        // not match the nonce in `appleCredential.identityToken`, sign in will fail.
        final authResult = await _auth.signInWithCredential(oauthCredential);

        final displayName =
            '${appleCredential.givenName} ${appleCredential.familyName}';

        print('userEmail: ${_auth.currentUser?.email ?? ''}');
        print('displayName: ${_auth.currentUser?.displayName ?? ''}');
        print('givenName: ${appleCredential.givenName ?? ''}');
        print('familyName: ${appleCredential.familyName ?? ''}');

        final fixDisplayNameFromApple = [
          appleCredential.givenName ?? 'Guest',
          appleCredential.familyName ?? '',
        ].join(' ').trim();

// ... once the authentication is complete

        if (fixDisplayNameFromApple != null &&
            _auth.currentUser?.displayName == null) {
          await _auth.currentUser?.updateDisplayName(fixDisplayNameFromApple);
          _auth.currentUser?.reload();
        }
        userSocialLogin(
            firstName: appleCredential.givenName ?? 'Guest',
            lastName: appleCredential.familyName ?? ' -',
            socialType: '4',
            email: _auth.currentUser?.email ?? '',
            phone: '');

        return null;
      } catch (exception) {
        print('exception ');

        print(exception);
      }
      return null;
    });
    return null;
  }

  // Login with Facebook

  // final FacebookAuth _facebookAuth = FacebookAuth.i;

  SocialLoginUserData? _user;

  SocialLoginUserData? get user => _user;

  void _updateFacebookUser(SocialLoginUserData? user) {
    _user = user;
  }

  // Future<LoginResult> _logIn() {
  //   return _facebookAuth.login();
  // }

  // Future<SocialLoginUserData?> get _getFacebookUser async {
  //   if (await _facebookAuth.accessToken != null) {
  //     final userData = await _facebookAuth.getUserData();
  //
  //     if (userData.isNotEmpty) {
  //       final user = SocialLoginUserData(
  //         userId: userData['id'],
  //         name: userData['name'],
  //         email: userData['email'],
  //         profilePicture: userData['picture']?['data']?['url'],
  //       );
  //       return user;
  //     }
  //   }
  //   return null;
  // }

  // Future<void> loginWithFacebook(BuildContext context) async {
  //   debugPrint('---------------- _loginWithFacebook ----------');
  //   isLoading(true);
  //   final result = await _facebookAuth.login();
  //   if (result.status == LoginStatus.success) {
  //     final user = await _getFacebookUser;
  //
  //     if (user != null) {
  //       _updateFacebookUser(user);
  //       debugPrint('Facebook Data: ${user}');
  //     }
  //   } else {
  //     appToastView(title: result.status.name);
  //     // ScaffoldMessenger.maybeOf(context)?.showSnackBar(
  //     //   SnackBar(
  //     //     content: Text(result.status.name),
  //     //   ),
  //     // );
  //   }
  //
  //   isLoading(false);
  // }

  // Future<void> logOutFromFacebook() {
  //   return _facebookAuth.logOut();
  // }
}
