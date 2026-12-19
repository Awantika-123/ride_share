import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/features/main/data/repo/main_repo.dart';

class MainController extends BaseController {
  MainController({required this.repo});

  final MainRepo repo;

  /// 0: Search, 1: Publish, 2: Your rides, 3: Inbox, 4: Profile
  final RxInt currentIndex = 0.obs;
  final RxInt unreadChatsCount = 1.obs;

  void changeTab(int index) {
    if (index == currentIndex.value) return;
    currentIndex.value = index;
  }

  void goToSearch() => changeTab(0);
  void goToPublish() => changeTab(1);
  void goToYourRides() => changeTab(2);
  void goToInbox() => changeTab(3);
  void goToProfile() => changeTab(4);
}
