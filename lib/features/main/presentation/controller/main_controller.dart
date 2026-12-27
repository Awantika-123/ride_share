import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/features/main/data/repo/main_repo.dart';

class MainController extends BaseController {
  MainController({required this.repo});

  final MainRepo repo;

  /// 0: Search, 1: Publish, 2: Your rides, 3: Inbox, 4: Profile
  final RxInt currentIndex = 0.obs;
  final RxInt unreadChatsCount = 0.obs;

  late final PageController pageController;

  @override
  void onInit() {
    super.onInit();
    pageController = PageController(initialPage: currentIndex.value);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void changeTab(int index) {
    if (index == currentIndex.value) return;
    currentIndex.value = index;
    if (pageController.hasClients) {
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void onPageChanged(int index) {
    if (currentIndex.value != index) {
      currentIndex.value = index;
    }
  }

  void goToSearch() => changeTab(0);
  void goToPublish() => changeTab(1);
  void goToYourRides() => changeTab(2);
  void goToInbox() => changeTab(3);
  void goToProfile() => changeTab(4);
}
