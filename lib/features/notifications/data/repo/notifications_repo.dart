import 'package:get/get.dart';
import 'package:rides_sharing/base/base_repository.dart';
import 'package:rides_sharing/core/network/api_constants.dart';
import 'package:rides_sharing/core/network/api_services.dart';
import 'package:rides_sharing/features/notifications/data/model/notification_model.dart';

abstract class NotificationsRepo extends BaseRepository {
  Future<NotificationsResponse> getNotifications();

  Future<void> markAsRead(int id);

  Future<void> markAllRead();
}

class NotificationsRepoImpl implements NotificationsRepo {
  final api = Get.find<ApiServices>();

  @override
  Future<NotificationsResponse> getNotifications() async {
    final response = await api.get(
      ApiConstants.notifications,
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to load notifications.',
      );
    }
    if (response.data is Map) {
      return NotificationsResponse.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    }
    if (response.data is List) {
      final items = (response.data as List)
          .whereType<Map>()
          .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      final unread = items.where((n) => !n.isRead).length;
      return NotificationsResponse(unreadCount: unread, items: items);
    }
    return const NotificationsResponse(
      unreadCount: 0,
      items: <NotificationModel>[],
    );
  }

  @override
  Future<void> markAsRead(int id) async {
    final response = await api.post(
      ApiConstants.notificationRead(id),
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to mark notification as read.',
      );
    }
  }

  @override
  Future<void> markAllRead() async {
    final response = await api.post(
      ApiConstants.notificationsReadAll,
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to mark all notifications as read.',
      );
    }
  }
}
