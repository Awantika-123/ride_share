import 'package:get/get.dart';
import 'package:rides_sharing/features/notifications/data/repo/notifications_repo.dart';
import 'package:rides_sharing/features/notifications/presentation/controller/notifications_controller.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<NotificationsRepo>()) {
      Get.lazyPut<NotificationsRepo>(() => NotificationsRepoImpl(), fenix: true);
    }
    Get.lazyPut<NotificationsController>(
      () => NotificationsController(repo: Get.find<NotificationsRepo>()),
      fenix: true,
    );
  }
}
