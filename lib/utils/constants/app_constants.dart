import 'package:flutter/foundation.dart';
import 'package:get/get_utils/src/platform/platform.dart';
import 'package:intl/intl.dart';

class AppConstants {
  // static const googleApiKey = 'AIzaSyBeJ93t2Qjo93irKMCaRmk_ZHlUWnj7OQE';
  static const googleApiKey = 'AIzaSyCBJ04dOS0wKNbQksxxZ47XvOtD06Vquco';

  static const supportTeamUrl = 'https://lunchboxtoday.com';
}

class Setup {
  static const bool isDebug = kDebugMode;

  // static String appName = Config.appName;
  // static String appVersion = Config.appVersion;
  static final String dataBaseName = '/${Config.appName.replaceAll(" ", "")}';
  // static String bio = "welcome_bio".tr(namedArgs: {"app_name": appName});

  static final List<String> allowedCountries =
      []; // ['FR', 'CA', 'US', 'AO', 'BR', 'IR'];
  static const int verificationCodeDigits = 6;

  static const int photoSliderDuration = 6;
  static const int photoNeededToRegister = 1;
  static const bool useWatermarkInPhotos = false;

  // Social login if config not available from cache or connection problem
  static const bool isFacebookLoginEnabled = false;
  static const bool isPhoneLoginEnabled = true;
  static const bool isGoogleLoginEnabled = false;
  static const bool isAppleLoginEnabled = false;
  static const bool isAppleLoginEnabledForIOS = false;

  // Additional Payments method, Google Play and Apple Pay are enabled by default
  static const bool isStripePaymentsEnabled = true;
  static const bool isPayPalPaymentsEnabled = true;

  // User fields
  static const int welcomeCredit = 10;
  static const int minimumAgeToRegister = 16;
  static const int maximumAgeToRegister = 80;
  static const int minDistanceBetweenUsers = 1;
  static const int maxDistanceBetweenUsers = 100;
  static const int maxUsersNearToShow = 50;

  static const int freeTicketsToInvite = 20;

  // Enable or Disable Ads and Premium.
  static const bool isPaidMessagesActivated = true;
  static const bool isCrushAdsEnabled = true;
  static const bool isAdsActivated = true;
  static const bool isPremiumEnabled = true;
  static const bool isNearByNativeAdsActivated = true;
  static const bool isEncountersNativeAdsActivated = false;
  static const bool isOpenAppAdsActivated = true;
  static const int ticketsAddedOnRewardedVideo = 5;

  //Giphy gifs parameters
  static const int gifLimit = 20;

  //Calls
  static const int callWaitingDuration = 30; // seconds
  static const int coinsNeededForVideoCallPerMinute =
      120; //Coins per minute needed to make video call
  static const int coinsNeededForVoiceCallPerMinute =
      60; //Coins per minute needed to make Voice call

  static const String withdrawCurrencyCode = "USD"; //Withdraw currency
  static const String withdrawCurrencySymbol = "\$"; //Withdraw currency symbol
  static const int percentageOfWithdraw = 50; //How many percent user get
  // static const String currencySymbol = "e£";
  static const String currencySymbol = "\$";

  //Withdraw calculations
  static const int diamondsEarnPercent = 69; //Percent to give the streamer.
  static const int withDrawPercent = 50; //Percent to give the streamer.
  static const int agencyPercent = 10; //Percent to give the agency.
  static const int diamondsNeededToRedeem =
      5000; // Minimum diamonds needed to redeem

  static bool isGoToCallScreen = true;
}

/// - Configurations Keys
class Config {
  static const String packageNameAndroid = "com.exapmle.app";
  static const String packageNamIOS = "com.example.app";
  static const String iosAppStoreId = "1662988918";
  static const String appName = "EthnoCart";
  static const String appVersion = "1.0.0";
  static const String companyName = "DigixValley";

  // - AdMob App ids
  static const String appIdAndroid = "appIdAndroid";
  static const String appIdIOS = "appIdIOS";

  static String appIdLive = GetPlatform.isAndroid ? appIdAndroid : appIdIOS;

  static String appIdTest = GetPlatform.isAndroid
      ? 'ca-app-pub-3940256099942544~3347511713'
      : 'ca-app-pub-3940256099942544~1458002511';

  static const String initialCountry = 'US'; // United States

  static const String serverUrl = "";
  static const String facebookAppId = "1279542542821787";
  static const String agoraAppId = "ADD HERE";

  // Languages
  static String defaultLanguage = "en"; // English is default language.
  // static List<Locale> languages = [Locale(defaultLanguage), Locale('en')];

  // Dynamic link
  static const String inviteSuffix = "invitee";

  static const String kUriPrefix = 'https://freebieclicks.page.link';

  static const String link = 'https://freebieclicks.page.link?ref=';

  static const int minimumAgeToRegister = 16;
  static bool minimumAgeAllowed(String birthDateString, String datePattern) {
    // Current time - at this moment
    DateTime today = DateTime.now();

    // Parsed date to check
    DateTime birthDate =
        DateFormat(datePattern, "en_US").parse(birthDateString);

    // Date to check but moved 18 years ahead
    DateTime adultDate = DateTime(
      birthDate.year + minimumAgeToRegister,
      birthDate.month,
      birthDate.day,
    );

    return adultDate.isBefore(today);
  }

  static String dateFormatDmy = "dd/MM/yyyy";

// How to use
// HelperFunctions.minimumAgeAllowed(value, HelperFunctions.dateFormatDmy)
}
