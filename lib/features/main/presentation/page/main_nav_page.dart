import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/features/chats/presentation/page/chat_list_page.dart';
import 'package:rides_sharing/features/main/presentation/controller/main_controller.dart';
import 'package:rides_sharing/features/main/presentation/widgets/main_bottom_nav_bar.dart';
import 'package:rides_sharing/features/profile/presentation/page/profile_page.dart';
import 'package:rides_sharing/features/publish_ride/presentation/page/publish_ride_page.dart';
import 'package:rides_sharing/features/rides/presentation/page/rides_page.dart';
import 'package:rides_sharing/features/trips/presentation/page/trips_page.dart';

class MainNavPage extends BaseWidget<MainController> {
  const MainNavPage({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  static const List<Widget> _pages = [
    TripsPage(),       // 0: Search
    PublishRidePage(), // 1: Publish
    RidesPage(),       // 2: Your rides
    ChatListPage(),    // 3: Inbox
    ProfilePage(),     // 4: Profile
  ];

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      final isHome = controller.currentIndex.value == 0;
      return PopScope(
        canPop: isHome,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !isHome) {
            controller.goToSearch();
          }
        },
        child: Scaffold(
          body: PageView(
            controller: controller.pageController,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: controller.onPageChanged,
            children: _pages,
          ),
          bottomNavigationBar: Obx(
            () => MainBottomNavBar(
              currentIndex: controller.currentIndex.value,
              unreadChats: controller.unreadChatsCount.value,
              onTabSelected: controller.changeTab,
            ),
          ),
        ),
      );
    });
  }
}
