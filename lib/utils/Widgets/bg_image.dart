import 'package:get/get.dart';
import 'package:transparent_image/transparent_image.dart';

import '../../Utils/app_imports/app_imports.dart';

class BGDarkCoverImage extends StatelessWidget {
  BGDarkCoverImage({Key? key, required this.child, this.image = ''})
      : super(key: key);
  Widget child;
  String image;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
            height: Get.height,
            width: Get.width,
            child: FadeInImage.memoryNetwork(
              placeholder: kTransparentImage,
              image: image,
              fit: BoxFit.cover,
            )
            // Image.asset(
            //   image,
            //   fit: BoxFit.cover,
            // ),
            ),
        Positioned(
            child: Container(
          height: Get.height,
          width: Get.width,
          decoration:
              BoxDecoration(color: AppColors.PRIMARY_COLOR.withOpacity(.5)),
          child: child,
        ))
      ],
    );
  }
}
