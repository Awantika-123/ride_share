import 'package:get/get.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/rides/presentation/controller/publish_ride_detail_controller.dart';

class PublishRideDetailBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<RidesRepo>()) {
      Get.lazyPut<RidesRepo>(() => RidesRepoImpl(), fenix: true);
    }
    Get.lazyPut<PublishRideDetailController>(
      () => PublishRideDetailController(repo: Get.find<RidesRepo>()),
      fenix: true,
    );
  }
}
