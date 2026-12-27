import 'package:get/get.dart';
import 'package:rides_sharing/features/chats/data/repo/chats_repo.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/rides/presentation/controller/booked_ride_detail_controller.dart';

class BookedRideDetailBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<RidesRepo>()) {
      Get.lazyPut<RidesRepo>(() => RidesRepoImpl());
    }
    if (!Get.isRegistered<ChatsRepo>()) {
      Get.lazyPut<ChatsRepo>(() => ChatsRepoImpl(), fenix: true);
    }
    Get.lazyPut<BookedRideDetailController>(
      () => BookedRideDetailController(
        repo: Get.find<RidesRepo>(),
        chatsRepo: Get.find<ChatsRepo>(),
      ),
    );
  }
}
