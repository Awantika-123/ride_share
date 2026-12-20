import 'package:rides_sharing/base/base_data_model.dart';

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.time,
    required this.isMine,
  });

  final String text;
  final String time;
  final bool isMine;
}

class ChatsModel extends BaseDataModel {
  ChatsModel({
    required this.id,
    required this.userName,
    required this.routeTitle,
    required this.lastMessage,
    required this.timeLabel,
    this.unreadCount = 0,
    this.isOnline = false,
    this.avatarAsset,
    this.roleLabel = 'Verified driver',
    this.seatLabel = '1 seat',
    this.rideIndex,
    this.isVerified = true,
  });

  final String id;
  final String userName;
  final String routeTitle;
  final String lastMessage;
  final String timeLabel;
  final int unreadCount;
  final bool isOnline;
  final String? avatarAsset;
  final String roleLabel;
  final String seatLabel;
  final int? rideIndex;
  final bool isVerified;

  String get firstName => userName.trim().split(' ').first;

  String get initials {
    final parts = userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  ChatsModel copyWith({
    String? id,
    String? userName,
    String? routeTitle,
    String? lastMessage,
    String? timeLabel,
    int? unreadCount,
    bool? isOnline,
    String? avatarAsset,
    String? roleLabel,
    String? seatLabel,
    int? rideIndex,
    bool? isVerified,
  }) {
    return ChatsModel(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      routeTitle: routeTitle ?? this.routeTitle,
      lastMessage: lastMessage ?? this.lastMessage,
      timeLabel: timeLabel ?? this.timeLabel,
      unreadCount: unreadCount ?? this.unreadCount,
      isOnline: isOnline ?? this.isOnline,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      roleLabel: roleLabel ?? this.roleLabel,
      seatLabel: seatLabel ?? this.seatLabel,
      rideIndex: rideIndex ?? this.rideIndex,
      isVerified: isVerified ?? this.isVerified,
    );
  }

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
      avatarAsset: json['avatar_asset'] as String?,
      roleLabel: json['role_label'] as String? ?? 'Verified driver',
      seatLabel: json['seat_label'] as String? ?? '1 seat',
      rideIndex: json['ride_index'] as int?,
      isVerified: json['is_verified'] as bool? ?? true,
    );
  }
}

class _Helper extends BaseDataModel {}
