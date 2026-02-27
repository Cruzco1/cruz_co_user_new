import 'package:truck_dropp/Utils/app_imports/app_imports.dart';

class OnboardingContents {
  final String title;
  final String image;
  final String desc;

  OnboardingContents({
    required this.title,
    required this.image,
    required this.desc,
  });
}

List<OnboardingContents> contents = [
  OnboardingContents(
    title: "fresh_warm_menu",
    image: AppImages.onboarding1Svg,
    desc: "order_your_favourite",
  ),
  OnboardingContents(
    title: "discover_delight",
    image: AppImages.onboarding2Svg,
    desc: "a_world_off",
  ),
  OnboardingContents(
    title: "fast_food",
    image: AppImages.onboarding3Svg,
    desc: "with_the_fastest",
  ),
];
