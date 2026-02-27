import 'package:get/get.dart';
import 'package:truck_dropp/Utils/app_imports/app_imports.dart';
import 'package:truck_dropp/app_modules/onboarding_screens/view/size_config.dart';

import 'onboarding_contents.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late PageController _controller;

  @override
  void initState() {
    _controller = PageController();
    super.initState();
  }

  int _currentPage = 0;
  List colors = [
    AppColors.WHITE_COLOR,
    AppColors.WHITE_COLOR,
    AppColors.WHITE_COLOR,
  ];

  AnimatedContainer _buildDots({
    int? index,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(
          Radius.circular(50),
        ),
        color: _currentPage == index ? AppColors.PRIMARY_COLOR : AppColors.GRAY,
      ),
      margin: const EdgeInsets.only(right: 5),
      height: 10,
      curve: Curves.easeIn,
      width: _currentPage == index ? 20 : 10,
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    double width = SizeConfig.screenW!;
    double height = SizeConfig.screenH!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // backgroundColor: colors[_currentPage],
      body: SafeArea(
        child: Column(
          children: [
            vSizedBox(),
            _currentPage == 2
                ? SizedBox(
                    height: Get.height * .05,
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          // _controller.jumpToPage(2);
                          navigateToAuthScreen();
                        },
                        style: TextButton.styleFrom(
                          elevation: 0,
                          textStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: (width <= 550) ? 13 : 17,
                          ),
                        ),
                        child: AppText(
                            text: "Skip".tr,
                            size: 16,
                            color: Get.isDarkMode
                                ? AppColors.WHITE_COLOR
                                : AppColors.BLACK,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
            Expanded(
              flex: 4,
              child: PageView.builder(
                physics: const BouncingScrollPhysics(),
                controller: _controller,
                onPageChanged: (value) => setState(() => _currentPage = value),
                itemCount: contents.length,
                itemBuilder: (context, i) {
                  return Padding(
                    padding: EdgeInsets.all(Get.height > 535 ? 40.0 : 25.0),
                    child: Column(
                      children: [
                        // vSizedBox(),
                        SvgPicture.asset(
                          contents[i].image,
                          height: Get.height > 535
                              ? Get.height * .25
                              : Get.height * .2,
                        ),
                        SizedBox(
                          height: (height >= 840) ? 60 : 30,
                        ),
                        Text(
                          contents[i].title.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: "Nunito",
                            fontWeight: FontWeight.w400,
                            fontSize: (width <= 550) ? width / 15 : width / 10,
                          ),
                        ),
                        SizedBox(height: Get.height * 0.03),
                        Text(
                          contents[i].desc.tr,
                          style: TextStyle(
                            fontFamily: "Nunito",
                            fontWeight: FontWeight.w300,
                            fontSize: (width <= 550) ? 16 : 24,
                          ),
                          textAlign: TextAlign.center,
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    contents.length,
                    (int index) => _buildDots(
                      index: index,
                    ),
                  ),
                ),
                _currentPage + 1 == contents.length
                    ? Padding(
                        padding: const EdgeInsets.all(30),
                        child: ElevatedButton(
                          onPressed: () {
                            navigateToAuthScreen();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.PRIMARY_COLOR,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                            padding: (width <= 550)
                                ? const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 20)
                                : EdgeInsets.symmetric(
                                    horizontal: width * 0.2, vertical: 25),
                            textStyle:
                                TextStyle(fontSize: (width <= 550) ? 13 : 17),
                          ),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.WHITE_COLOR,
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(30),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                _controller.nextPage(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeIn,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.PRIMARY_COLOR,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                elevation: 0,
                                padding: (width <= 550)
                                    ? const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 20)
                                    : const EdgeInsets.symmetric(
                                        horizontal: 30, vertical: 25),
                              ),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                color: AppColors.WHITE_COLOR,
                              ),
                            ),
                          ],
                        ),
                      )
              ],
            ),
          ],
        ),
      ),
    );
  }
}

navigateToAuthScreen() {
  storageBox.write(StorageConstants.skipOnBoarding, true);

  Get.toNamed('mainAuthScreen');
}
