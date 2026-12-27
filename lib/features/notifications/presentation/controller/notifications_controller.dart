import 'package:get/get.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/features/notifications/data/model/notification_model.dart';
import 'package:rides_sharing/features/notifications/data/repo/notifications_repo.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';

class NotificationsController extends BaseController {
  NotificationsController({required this.repo});

  final NotificationsRepo repo;

  final RxList<NotificationModel> items = <NotificationModel>[].obs;
  final RxInt unreadCount = 0.obs;
  final RxBool isLoadingNotifications = false.obs;
  final RxBool isMarkingAll = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (session.isLoggedIn) {
      fetchNotifications();
    }
  }

  Future<void> fetchNotifications() async {
    isLoadingNotifications.value = true;
    errorMessage.value = '';
    try {
      final result = await repo.getNotifications();
      items.assignAll(result.items);
      unreadCount.value = result.unreadCount;
      if (Get.isRegistered<UserProfileState>()) {
        UserProfileState.to.unreadNotifications.value = result.unreadCount;
      }
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      errorMessage.value =
          msg.isNotEmpty ? msg : 'Could not load notifications.';
      printMessage('⚠️ fetchNotifications error: ${errorMessage.value}');
    } finally {
      isLoadingNotifications.value = false;
    }
  }

  Future<void> openNotification(NotificationModel item) async {
    if (!item.isRead) {
      final idx = items.indexWhere((n) => n.id == item.id);
      if (idx != -1) {
        items[idx] = item.copyWith(isRead: true);
        if (unreadCount.value > 0) unreadCount.value--;
        if (Get.isRegistered<UserProfileState>()) {
          UserProfileState.to.unreadNotifications.value = unreadCount.value;
        }
      }
      try {
        await repo.markAsRead(item.id);
      } on Exception catch (e) {
        printMessage('⚠️ markAsRead notification error: $e');
      }
    }

    final rideId = item.rideId;
    if (rideId != null && rideId > 0) {
      final type = item.type.toLowerCase();
      if (type.contains('request') || type.contains('driver')) {
        Get.toNamed(AppRoutes.publishRideDetails, arguments: rideId);
      } else if (type.contains('booking')) {
        Get.toNamed(AppRoutes.bookedRideDetails, arguments: rideId);
      } else {
        Get.toNamed(AppRoutes.rideDetails, arguments: rideId);
      }
    }
  }

  Future<void> markAllRead() async {
    if (isMarkingAll.value || unreadCount.value == 0) return;
    isMarkingAll.value = true;
    try {
      await repo.markAllRead();
      items.assignAll(items.map((n) => n.copyWith(isRead: true)).toList());
      unreadCount.value = 0;
      if (Get.isRegistered<UserProfileState>()) {
        UserProfileState.to.unreadNotifications.value = 0;
      }
      CustomSnackBar.showSuccess(message: 'All notifications marked as read.');
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Failed to mark all as read.',
      );
    } finally {
      isMarkingAll.value = false;
    }
  }
}
