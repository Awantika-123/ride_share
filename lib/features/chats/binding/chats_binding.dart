import 'package:get/get.dart';
import 'package:rides_sharing/features/chats/data/repo/chats_repo.dart';
import 'package:rides_sharing/features/chats/presentation/controller/chats_controller.dart';

class ChatsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChatsRepo>(() => ChatsRepoImpl(), fenix: true);
    Get.lazyPut<ChatsController>(
      () => ChatsController(repo: Get.find<ChatsRepo>()),
      fenix: true,
    );
  }
}
