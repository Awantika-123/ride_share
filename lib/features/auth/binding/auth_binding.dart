import 'package:get/get.dart';
import 'package:rides_sharing/features/auth/data/repo/auth_repo.dart';
import 'package:rides_sharing/features/auth/presentation/controller/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepo>(() => AuthRepoImpl());
    Get.lazyPut<AuthController>(
      () => AuthController(repo: Get.find<AuthRepo>()),
    );
  }
}
