import 'package:rides_sharing/base/base_data_model.dart';

class ChatsModel extends BaseDataModel {
  ChatsModel({
    required this.id,
    required this.userName,
    required this.routeTitle,
    required this.lastMessage,
    required this.timeLabel,
    this.unreadCount = 0,
    this.isOnline = false,
  });

  final String id;
  final String userName;
  final String routeTitle;
  final String lastMessage;
  final String timeLabel;
  final int unreadCount;
  final bool isOnline;

  factory ChatsModel.fromJson(Map<String, dynamic> json) {
    final m = _Helper();
    return ChatsModel(
      id: m.safeString(json['id']),
      userName: m.safeString(json['user_name']),
      routeTitle: m.safeString(json['route_title']),
      lastMessage: m.safeString(json['last_message']),
      timeLabel: m.safeString(json['time_label']),
      unreadCount: m.safeInt(json['unread_count']),
      isOnline: m.safeBool(json['is_online']),
    );
  }
}

class _Helper extends BaseDataModel {}
