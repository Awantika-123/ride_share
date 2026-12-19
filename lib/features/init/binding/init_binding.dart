import 'package:get/get.dart';
import 'package:rides_sharing/features/init/data/repo/init_repo.dart';
import 'package:rides_sharing/features/init/presentation/controller/init_controller.dart';

class InitBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InitRepo>(() => InitRepoImpl());
    Get.lazyPut<InitController>(
      () => InitController(repo: Get.find<InitRepo>()),
    );
  }
}
