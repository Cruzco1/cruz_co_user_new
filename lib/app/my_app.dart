import 'package:get/get.dart';
import 'package:toast/toast.dart';

import '../utils/app_imports/app_imports.dart';
import '../utils/constants/app_constants.dart';

class MyApp extends StatefulWidget {
  MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  // For Firebase uncomment
  // final Future<FirebaseApp> _initialization = Firebase.initializeApp();
  var country = storageBox.read(StorageConstants.langCountry) ?? 'US'; // 'US'
  var lang = storageBox.read(StorageConstants.langCode) ?? 'en'; // 'French'

  @override
  void dispose() {
    // TODO: implement dispose
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void initState() {
    // storageBox.erase();
    WidgetsBinding.instance.addObserver(this);
    langController.changeLanguage(lang.toString(), country.toString());

    super.initState();
  }

  // @override
  // Widget build(BuildContext context) {
  //   debugPrint('build- MyApp');
  //   ToastContext().init(context);
  //   return AppAnnotatedRegionWidget(
   //       translations: LocalizationModel(),
  //       fallbackLocale: Locale(country.toString(), lang.toString()),
  //       useInheritedMediaQuery: false,
  //       debugShowCheckedModeBanner: false,
  //       initialRoute: AppPages.initialRoute,
  //       title: Config.appName, //'Truck Dropp',
  //       // home: Dashboard(),
  //       getPages: AppPages.routes,
  //     ),
  //   );

  //   // ScreenUtilInit(
  //   //   designSize: Size(Get.width, Get.height),
  //   //   minTextAdapt: true,
  //   //   splitScreenMode: true,
  //   //   // Use builder only if you need to use library outside ScreenUtilInit context
  //   //   builder: (_, child) {
  //   //     return AppAnnotatedRegionWidget(
  //   //       child: GetMaterialApp(
  //   //         translations: LocalizationModel(),
  //   //         fallbackLocale: Locale(country.toString(), lang.toString()),
  //   //         useInheritedMediaQuery: false,
  //   //         debugShowCheckedModeBanner: false,
  //   //         initialRoute: AppPages.initialRoute,
  //   //         title: Config.appName, //'Truck Dropp',
  //   //         // home: Dashboard(),
  //   //         getPages: AppPages.routes,
  //   //       ),
  //   //     );
  //   //   },
  //   //   child: const SplashScreenView());
  // }

  @override
  Widget build(BuildContext context) {
    debugPrint('build- MyApp');
    ToastContext().init(context);
    return AppAnnotatedRegionWidget(
      child: GetMaterialApp(
        translations: LocalizationModel(),
        fallbackLocale: Locale(country.toString(), lang.toString()),
        useInheritedMediaQuery: false,
        debugShowCheckedModeBanner: false,
        initialRoute: AppPages.initialRoute,
        title: 'Cruz Co',
        getPages: AppPages.routes,

        // ✅ Yeh add karein - font size fixed rahega
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaleFactor: 1.0, // Fixed font size
            ),
            child: child!,
          );
        },
      ),
    );
  }
}

// - Keyboard hide by tapping
class AppAnnotatedRegionWidget extends StatelessWidget {
  const AppAnnotatedRegionWidget({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness:
              Theme.of(context).brightness == Brightness.dark
                  ? Brightness.light
                  : Brightness.dark,
          systemNavigationBarContrastEnforced: true,
        ),
        child: child,
      ),
    );
  }
}
