import 'package:get/get.dart';
import 'package:rides_sharing/features/chats/data/repo/chats_repo.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/rides/presentation/controller/booked_ride_detail_controller.dart';
import 'package:rides_sharing/features/trips/data/repo/trips_repo.dart';

class BookedRideDetailBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<RidesRepo>()) {
      Get.lazyPut<RidesRepo>(() => RidesRepoImpl(), fenix: true);
    }
    if (!Get.isRegistered<TripsRepo>()) {
      Get.lazyPut<TripsRepo>(() => TripsRepoImpl(), fenix: true);
    }
    if (!Get.isRegistered<ChatsRepo>()) {
      Get.lazyPut<ChatsRepo>(() => ChatsRepoImpl(), fenix: true);
    }
    Get.lazyPut<BookedRideDetailController>(
      () => BookedRideDetailController(
        repo: Get.find<RidesRepo>(),
        chatsRepo: Get.find<ChatsRepo>(),
        tripsRepo: Get.find<TripsRepo>(),
      ),
      fenix: true,
    );
  }
}
