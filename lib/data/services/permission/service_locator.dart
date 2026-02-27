import 'package:get_it/get_it.dart';

import 'camera_gallery_permission.dart';

final getIt = GetIt.instance;

setupServiceLocator() {
  getIt.registerSingleton<PermissionService>(
      PermissionHandlerPermissionService());
}
