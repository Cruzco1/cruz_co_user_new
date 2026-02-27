import 'package:get/get.dart';

class IntroductionAnimationController extends GetxController {
  final _obj = ''.obs;

  set obj(value) => _obj.value = value;

  get obj => _obj.value;
}
