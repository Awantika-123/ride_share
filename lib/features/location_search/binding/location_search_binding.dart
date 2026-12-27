import 'package:get/get.dart';
import 'package:rides_sharing/features/location_search/data/repo/location_search_repo.dart';
import 'package:rides_sharing/features/location_search/presentation/controller/location_controller.dart';

class LocationSearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LocationSearchRepo>(() => LocationSearchRepoImpl());
    Get.lazyPut<LocationController>(
      () => LocationController(repo: Get.find<LocationSearchRepo>()),
    );
  }
}
