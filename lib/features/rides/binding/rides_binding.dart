import 'package:get/get.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/rides/presentation/controller/rides_controller.dart';

class RidesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RidesRepo>(() => RidesRepoImpl());
    Get.lazyPut<RidesController>(
      () => RidesController(repo: Get.find<RidesRepo>()),
    );
  }
}
