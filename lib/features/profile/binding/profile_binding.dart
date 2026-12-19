import 'package:get/get.dart';
import 'package:rides_sharing/features/profile/data/repo/profile_repo.dart';
import 'package:rides_sharing/features/profile/presentation/controller/profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileRepo>(() => ProfileRepoImpl());
    Get.lazyPut<ProfileController>(
      () => ProfileController(repo: Get.find<ProfileRepo>()),
    );
  }
}
