import 'package:get/get.dart';
import 'package:rides_sharing/features/publish_ride/data/repo/publish_ride_repo.dart';
import 'package:rides_sharing/features/publish_ride/presentation/controller/publish_ride_controller.dart';

class PublishRideBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PublishRideRepo>(() => PublishRideRepoImpl());
    Get.lazyPut<PublishRideController>(
      () => PublishRideController(repo: Get.find<PublishRideRepo>()),
    );
  }
}
