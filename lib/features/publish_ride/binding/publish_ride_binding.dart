import 'package:get/get.dart';
import 'package:rides_sharing/features/profile/data/repo/profile_repo.dart';
import 'package:rides_sharing/features/publish_ride/data/repo/publish_ride_repo.dart';
import 'package:rides_sharing/features/publish_ride/presentation/controller/publish_ride_controller.dart';

class PublishRideBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ProfileRepo>()) {
      Get.lazyPut<ProfileRepo>(() => ProfileRepoImpl());
    }
    Get.lazyPut<PublishRideRepo>(() => PublishRideRepoImpl());
    Get.lazyPut<PublishRideController>(
      () => PublishRideController(
        repo: Get.find<PublishRideRepo>(),
        profileRepo: Get.find<ProfileRepo>(),
      ),
    );
  }
}
