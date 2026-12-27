import 'package:get/get.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/rides/presentation/controller/rides_controller.dart';
import 'package:rides_sharing/features/trips/data/repo/trips_repo.dart';

class RidesBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<RidesRepo>()) {
      Get.lazyPut<RidesRepo>(() => RidesRepoImpl());
    }
    if (!Get.isRegistered<TripsRepo>()) {
      Get.lazyPut<TripsRepo>(() => TripsRepoImpl());
    }
    Get.lazyPut<RidesController>(
      () => RidesController(
        repo: Get.find<RidesRepo>(),
        tripsRepo: Get.find<TripsRepo>(),
      ),
    );
  }
}
