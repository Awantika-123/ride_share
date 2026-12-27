import 'package:get/get.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/rides/presentation/controller/available_rides_controller.dart';

class AvailableRidesBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<RidesRepo>()) {
      Get.lazyPut<RidesRepo>(() => RidesRepoImpl(), fenix: true);
    }
    Get.lazyPut<AvailableRidesController>(
      () => AvailableRidesController(repo: Get.find<RidesRepo>()),
      fenix: true,
    );
  }
}
