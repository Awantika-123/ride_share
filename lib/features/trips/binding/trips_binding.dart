import 'package:get/get.dart';
import 'package:rides_sharing/features/trips/data/repo/trips_repo.dart';
import 'package:rides_sharing/features/trips/presentation/controller/trips_controller.dart';

class TripsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TripsRepo>(() => TripsRepoImpl());
    Get.lazyPut<TripsController>(
      () => TripsController(repo: Get.find<TripsRepo>()),
    );
  }
}
