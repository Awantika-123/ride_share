import 'package:get/get.dart';
import 'package:rides_sharing/features/chats/binding/chats_binding.dart';
import 'package:rides_sharing/features/main/data/repo/main_repo.dart';
import 'package:rides_sharing/features/main/presentation/controller/main_controller.dart';
import 'package:rides_sharing/features/profile/binding/profile_binding.dart';
import 'package:rides_sharing/features/publish_ride/binding/publish_ride_binding.dart';
import 'package:rides_sharing/features/rides/binding/rides_binding.dart';
import 'package:rides_sharing/features/trips/binding/trips_binding.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainRepo>(() => MainRepoImpl());
    Get.lazyPut<MainController>(
      () => MainController(repo: Get.find<MainRepo>()),
    );

    TripsBinding().dependencies();
    PublishRideBinding().dependencies();
    RidesBinding().dependencies();
    ChatsBinding().dependencies();
    ProfileBinding().dependencies();
  }
}
