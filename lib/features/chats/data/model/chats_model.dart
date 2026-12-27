import 'package:rides_sharing/base/base_data_model.dart';

class ChatMessage extends BaseDataModel {
  ChatMessage({
    this.id = '',
    this.senderId,
    required this.text,
    this.time = '',
    required this.isMine,
    this.isRead = false,
    this.createdAt,
  });

  final String id;
  final int? senderId;
  final String text;
  final String time;
  final bool isMine;
  final bool isRead;
  final DateTime? createdAt;

  String get displayTime {
    if (time.isNotEmpty) return time;
    final dt = createdAt?.toLocal();
    if (dt == null) return '';
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mins = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${hour12.toString().padLeft(2, '0')}:$mins $period';
  }

  String get dateGroupLabel {
    final dt = createdAt?.toLocal();
    if (dt == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(msgDay).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final m = _ChatParser();
    final rawSenderId = json['sender_id'];
    final senderId = rawSenderId == null
        ? null
        : (rawSenderId is int
              ? rawSenderId
              : int.tryParse(rawSenderId.toString()));
    return ChatMessage(
      id: m.safeString(json['id']),
      senderId: senderId,
      text: m.safeString(json['text'] ?? json['message'] ?? json['body']),
      time: m.safeString(json['time_label'] ?? json['time']),
      isMine: m.safeBool(json['is_mine']),
      isRead: m.safeBool(json['is_read']),
      createdAt: m.parseNullableDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'sender_id': senderId,
      'text': text,
      'time_label': time,
      'is_mine': isMine,
      'is_read': isRead,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

class ChatsListResponse {
  const ChatsListResponse({
    required this.totalUnread,
    required this.items,
  });

  final int totalUnread;
  final List<ChatsModel> items;

  factory ChatsListResponse.fromJson(Map<String, dynamic> json) {
    final m = _ChatParser();
    final rawItems = json['items'] ?? json['chats'] ?? json['conversations'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map((e) => ChatsModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : <ChatsModel>[];
    final computedUnread = items.fold<int>(0, (sum, c) => sum + c.unreadCount);
    return ChatsListResponse(
      totalUnread: json['total_unread'] != null
          ? m.safeInt(json['total_unread'])
          : computedUnread,
      items: items,
    );
  }
}

class ChatsModel extends BaseDataModel {
  ChatsModel({
    required this.id,
    this.rideId,
    this.participantId,
    required this.userName,
    required this.routeTitle,
    required this.lastMessage,
    required this.timeLabel,
    this.unreadCount = 0,
    this.isOnline = false,
    this.avatarUrl,
    this.roleLabel = 'Traveller',
    this.seatLabel = '',
    this.isVerified = false,
  });

  final String id;
  final int? rideId;
  final int? participantId;
  final String userName;
  final String routeTitle;
  final String lastMessage;
  final String timeLabel;
  final int unreadCount;
  final bool isOnline;
  final String? avatarUrl;
  final String roleLabel;
  final String seatLabel;
  final bool isVerified;

  bool get hasNetworkAvatar =>
      avatarUrl != null && avatarUrl!.trim().startsWith('http');

  bool get hasRideId => rideId != null && rideId! > 0;

  String get firstName {
    final trimmed = userName.trim();
    if (trimmed.isEmpty) return 'traveller';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  ChatsModel copyWith({
    String? id,
    int? rideId,
    int? participantId,
    String? userName,
    String? routeTitle,
    String? lastMessage,
    String? timeLabel,
    int? unreadCount,
    bool? isOnline,
    String? avatarUrl,
    String? roleLabel,
    String? seatLabel,
    bool? isVerified,
  }) {
    return ChatsModel(
      id: id ?? this.id,
      rideId: rideId ?? this.rideId,
      participantId: participantId ?? this.participantId,
      userName: userName ?? this.userName,
      routeTitle: routeTitle ?? this.routeTitle,
      lastMessage: lastMessage ?? this.lastMessage,
      timeLabel: timeLabel ?? this.timeLabel,
      unreadCount: unreadCount ?? this.unreadCount,
      isOnline: isOnline ?? this.isOnline,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      roleLabel: roleLabel ?? this.roleLabel,
      seatLabel: seatLabel ?? this.seatLabel,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  factory ChatsModel.fromJson(Map<String, dynamic> json) {
    final m = _ChatParser();
    final participant = json['participant'] is Map
        ? Map<String, dynamic>.from(json['participant'] as Map)
        : const <String, dynamic>{};

    final rawRideId = json['ride_id'];
    final rideId = rawRideId == null
        ? null
        : (rawRideId is int ? rawRideId : int.tryParse(rawRideId.toString()));

    final rawParticipantId = participant['id'] ?? json['participant_id'];
    final participantId = rawParticipantId == null
        ? null
        : (rawParticipantId is int
              ? rawParticipantId
              : int.tryParse(rawParticipantId.toString()));

    final rawAvatar =
        participant['avatar_url'] ??
        participant['profile_photo_url'] ??
        json['avatar_url'] ??
        json['avatar_asset'];

    return ChatsModel(
      id: m.safeString(json['id']),
      rideId: rideId,
      participantId: participantId,
      userName: m.safeString(
        participant['name'] ?? json['user_name'],
        defaultValue: 'Traveller',
      ),
      routeTitle: m.safeString(json['route_title']),
      lastMessage: m.safeString(json['last_message']),
      timeLabel: m.safeString(json['time_label']),
      unreadCount: m.safeInt(json['unread_count']),
      isOnline: m.safeBool(participant['is_online'] ?? json['is_online']),
      avatarUrl: rawAvatar?.toString(),
      roleLabel: m.safeString(
        participant['role_label'] ?? json['role_label'],
        defaultValue: 'Traveller',
      ),
      seatLabel: m.safeString(json['seat_label']),
      isVerified: m.safeBool(participant['is_verified'] ?? json['is_verified']),
    );
  }
}

class _ChatParser extends BaseDataModel {
  DateTime? parseNullableDateTime(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }
}
