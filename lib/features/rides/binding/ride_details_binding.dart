import 'package:get/get.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/rides/presentation/controller/ride_details_controller.dart';
import 'package:rides_sharing/features/trips/data/repo/trips_repo.dart';

class RideDetailsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<RidesRepo>()) {
      Get.lazyPut<RidesRepo>(() => RidesRepoImpl(), fenix: true);
    }
    if (!Get.isRegistered<TripsRepo>()) {
      Get.lazyPut<TripsRepo>(() => TripsRepoImpl(), fenix: true);
    }
    Get.lazyPut<RideDetailsController>(
      () => RideDetailsController(repo: Get.find<RidesRepo>()),
      fenix: true,
    );
  }
}
