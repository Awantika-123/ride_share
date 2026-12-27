import 'package:rides_sharing/base/base_data_model.dart';

const List<String> _kMonths = [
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

String _formatClock(DateTime dt) {
  final local = dt.toLocal();
  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final mins = local.minute.toString().padLeft(2, '0');
  final period = local.hour >= 12 ? 'PM' : 'AM';
  return '${hour12.toString().padLeft(2, '0')}:$mins $period';
}

String _formatShortDate(DateTime dt) {
  final local = dt.toLocal();
  return '${local.day} ${_kMonths[local.month - 1]}';
}

String _formatRelativeTime(DateTime? dt) {
  if (dt == null) return '';
  final local = dt.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return _formatClock(local);
  if (diff == 1) return 'Yesterday';
  return _formatShortDate(local);
}

class ChatRideSummaryModel extends BaseDataModel {
  ChatRideSummaryModel({
    this.id = 0,
    this.originCity = '',
    this.destinationCity = '',
    this.departureAt,
    this.status = '',
  });

  final int id;
  final String originCity;
  final String destinationCity;
  final DateTime? departureAt;
  final String status;

  String get routeCities {
    if (originCity.isNotEmpty && destinationCity.isNotEmpty) {
      return '$originCity → $destinationCity';
    }
    return originCity.isNotEmpty ? originCity : destinationCity;
  }

  String get departureLabel {
    final dt = departureAt?.toLocal();
    if (dt == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(dt.year, dt.month, dt.day);
    final dayPart = day == today ? 'Today' : _formatShortDate(dt);
    return '$dayPart ${_formatClock(dt)}';
  }

  String get routeTitle {
    final cities = routeCities;
    final dep = departureLabel;
    if (cities.isNotEmpty && dep.isNotEmpty) return '$cities • $dep';
    return cities.isNotEmpty ? cities : dep;
  }

  factory ChatRideSummaryModel.fromJson(Map<String, dynamic> json) {
    final m = _ChatParser();
    return ChatRideSummaryModel(
      id: m.safeInt(json['id']),
      originCity: m.safeString(json['origin_city']),
      destinationCity: m.safeString(json['destination_city']),
      departureAt: m.parseNullableDateTime(json['departure_at']),
      status: m.safeString(json['status']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'origin_city': originCity,
      'destination_city': destinationCity,
      'departure_at': departureAt?.toIso8601String(),
      'status': status,
    };
  }
}

class ChatUserModel extends BaseDataModel {
  ChatUserModel({
    this.id = 0,
    this.name = '',
    this.profilePhotoUrl,
    this.roleLabel = 'Traveller',
    this.isVerified = false,
    this.isOnline = false,
  });

  final int id;
  final String name;
  final String? profilePhotoUrl;
  final String roleLabel;
  final bool isVerified;
  final bool isOnline;

  String get displayName => name.trim().isNotEmpty ? name.trim() : 'Traveller';

  bool get hasNetworkAvatar =>
      profilePhotoUrl != null && profilePhotoUrl!.trim().startsWith('http');

  String get firstName => displayName.split(RegExp(r'\s+')).first;

  String get initials {
    final parts = displayName.split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory ChatUserModel.fromJson(Map<String, dynamic> json) {
    final m = _ChatParser();
    final rawPhoto = json['profile_photo_url'] ?? json['avatar_url'];
    return ChatUserModel(
      id: m.safeInt(json['id']),
      name: m.safeString(json['name']),
      profilePhotoUrl: rawPhoto?.toString(),
      roleLabel: m.safeString(json['role_label'], defaultValue: 'Traveller'),
      isVerified: m.safeBool(json['is_verified']),
      isOnline: m.safeBool(json['is_online']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'profile_photo_url': profilePhotoUrl,
      'role_label': roleLabel,
      'is_verified': isVerified,
      'is_online': isOnline,
    };
  }
}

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
    return dt != null ? _formatClock(dt) : '';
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
    return '${_formatShortDate(dt)} ${dt.year}';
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
    this.bookingId,
    this.rideSummary,
    ChatUserModel? otherUser,
    this.participantId,
    String? userName,
    String? routeTitle,
    this.lastMessage = '',
    String? timeLabel,
    this.lastMessageAt,
    this.unreadCount = 0,
    bool? isOnline,
    String? avatarUrl,
    String? roleLabel,
    this.seatLabel = '',
    bool? isVerified,
  }) : otherUser =
           otherUser ??
           ChatUserModel(
             id: participantId ?? 0,
             name: userName ?? '',
             profilePhotoUrl: avatarUrl,
             roleLabel: roleLabel ?? 'Traveller',
             isVerified: isVerified ?? false,
             isOnline: isOnline ?? false,
           ),
       _routeTitle = routeTitle ?? '',
       _timeLabel = timeLabel ?? '';

  final String id;
  final int? rideId;
  final int? bookingId;
  final ChatRideSummaryModel? rideSummary;
  final ChatUserModel otherUser;
  final int? participantId;
  final String _routeTitle;
  final String lastMessage;
  final String _timeLabel;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final String seatLabel;

  // --- Formatting & UI-ready getters ---

  String get userName => otherUser.displayName;
  String? get avatarUrl => otherUser.profilePhotoUrl;
  String get roleLabel => otherUser.roleLabel;
  bool get isVerified => otherUser.isVerified;
  bool get isOnline => otherUser.isOnline;
  bool get hasNetworkAvatar => otherUser.hasNetworkAvatar;
  String get firstName => otherUser.firstName;
  String get initials => otherUser.initials;

  bool get hasRideId => (rideId ?? rideSummary?.id ?? 0) > 0;
  bool get hasLastMessage => lastMessage.trim().isNotEmpty;
  String get lastMessagePreview =>
      hasLastMessage ? lastMessage : 'No messages yet';

  String get routeTitle =>
      _routeTitle.isNotEmpty ? _routeTitle : (rideSummary?.routeTitle ?? '');

  String get timeLabel =>
      _timeLabel.isNotEmpty ? _timeLabel : _formatRelativeTime(lastMessageAt);

  ChatsModel copyWith({
    String? id,
    int? rideId,
    int? bookingId,
    ChatRideSummaryModel? rideSummary,
    ChatUserModel? otherUser,
    int? participantId,
    String? userName,
    String? routeTitle,
    String? lastMessage,
    String? timeLabel,
    DateTime? lastMessageAt,
    int? unreadCount,
    bool? isOnline,
    String? avatarUrl,
    String? roleLabel,
    String? seatLabel,
    bool? isVerified,
  }) {
    final updatedUser =
        otherUser ??
        ChatUserModel(
          id: participantId ?? this.otherUser.id,
          name: userName ?? this.otherUser.name,
          profilePhotoUrl: avatarUrl ?? this.otherUser.profilePhotoUrl,
          roleLabel: roleLabel ?? this.otherUser.roleLabel,
          isVerified: isVerified ?? this.otherUser.isVerified,
          isOnline: isOnline ?? this.otherUser.isOnline,
        );

    return ChatsModel(
      id: id ?? this.id,
      rideId: rideId ?? this.rideId,
      bookingId: bookingId ?? this.bookingId,
      rideSummary: rideSummary ?? this.rideSummary,
      otherUser: updatedUser,
      participantId: participantId ?? this.participantId,
      routeTitle: routeTitle ?? _routeTitle,
      lastMessage: lastMessage ?? this.lastMessage,
      timeLabel: timeLabel ?? _timeLabel,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      seatLabel: seatLabel ?? this.seatLabel,
    );
  }

  factory ChatsModel.fromJson(Map<String, dynamic> json) {
    final m = _ChatParser();
    final rawSummary = json['ride_summary'];
    final rideSummary = rawSummary is Map
        ? ChatRideSummaryModel.fromJson(Map<String, dynamic>.from(rawSummary))
        : null;

    final rawUser = json['other_user'] ?? json['participant'];
    final otherUser = rawUser is Map
        ? ChatUserModel.fromJson(Map<String, dynamic>.from(rawUser))
        : ChatUserModel(
            id: m.safeInt(json['participant_id']),
            name: m.safeString(json['user_name']),
            profilePhotoUrl: json['avatar_url']?.toString(),
            roleLabel: m.safeString(
              json['role_label'],
              defaultValue: 'Traveller',
            ),
            isVerified: m.safeBool(json['is_verified']),
            isOnline: m.safeBool(json['is_online']),
          );

    final rawLastMessage = json['last_message'];
    final lastMessage = rawLastMessage is Map
        ? m.safeString(
            rawLastMessage['text'] ??
                rawLastMessage['body'] ??
                rawLastMessage['message'],
          )
        : m.safeString(rawLastMessage);

    final rawRideId = json['ride_id'] ?? rideSummary?.id;
    final rideId = rawRideId == null
        ? null
        : (rawRideId is int ? rawRideId : int.tryParse(rawRideId.toString()));

    final rawBookingId = json['booking_id'];
    final bookingId = rawBookingId == null
        ? null
        : (rawBookingId is int
              ? rawBookingId
              : int.tryParse(rawBookingId.toString()));

    return ChatsModel(
      id: m.safeString(json['id']),
      rideId: rideId,
      bookingId: bookingId,
      rideSummary: rideSummary,
      otherUser: otherUser,
      participantId: otherUser.id > 0 ? otherUser.id : null,
      routeTitle: m.safeString(json['route_title']),
      lastMessage: lastMessage,
      timeLabel: m.safeString(json['time_label']),
      lastMessageAt: m.parseNullableDateTime(json['last_message_at']),
      unreadCount: m.safeInt(json['unread_count']),
      seatLabel: m.safeString(json['seat_label']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'ride_id': rideId,
      'booking_id': bookingId,
      'ride_summary': rideSummary?.toJson(),
      'other_user': otherUser.toJson(),
      'last_message': lastMessage,
      'unread_count': unreadCount,
      'last_message_at': lastMessageAt?.toIso8601String(),
      'seat_label': seatLabel,
    };
  }
}

class _ChatParser extends BaseDataModel {
  DateTime? parseNullableDateTime(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }
}
