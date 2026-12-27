import 'package:rides_sharing/base/base_data_model.dart';

class NotificationModel extends BaseDataModel {
  NotificationModel({
    required this.id,
    this.title = '',
    this.body = '',
    this.type = '',
    this.data = const <String, dynamic>{},
    this.isRead = false,
    this.createdAt,
  });

  final int id;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic> data;
  final bool isRead;
  final DateTime? createdAt;

  String get displayTitle => title.isNotEmpty ? title : 'Notification';

  String get timeLabel {
    final dt = createdAt?.toLocal();
    if (dt == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) {
      final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final m = dt.minute.toString().padLeft(2, '0');
      final p = dt.hour >= 12 ? 'PM' : 'AM';
      return '${h.toString().padLeft(2, '0')}:$m $p';
    }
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
    return '${dt.day} ${months[dt.month - 1]}';
  }

  int? get rideId {
    final raw = data['ride_id'];
    if (raw == null) return null;
    return raw is int ? raw : int.tryParse(raw.toString());
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      body: body,
      type: type,
      data: data,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final m = _NotificationParser();
    final rawData = json['data'];
    return NotificationModel(
      id: m.safeInt(json['id']),
      title: m.safeString(json['title']),
      body: m.safeString(json['body'] ?? json['message']),
      type: m.safeString(json['type']),
      data: rawData is Map
          ? Map<String, dynamic>.from(rawData)
          : const <String, dynamic>{},
      isRead: m.safeBool(json['is_read']),
      createdAt: m.parseNullableDateTime(json['created_at']),
    );
  }
}

class NotificationsResponse {
  const NotificationsResponse({
    required this.unreadCount,
    required this.items,
  });

  final int unreadCount;
  final List<NotificationModel> items;

  factory NotificationsResponse.fromJson(Map<String, dynamic> json) {
    final m = _NotificationParser();
    final rawItems = json['items'] ?? json['notifications'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : <NotificationModel>[];
    final computed = items.where((n) => !n.isRead).length;
    return NotificationsResponse(
      unreadCount: json['unread_count'] != null
          ? m.safeInt(json['unread_count'])
          : computed,
      items: items,
    );
  }
}

class _NotificationParser extends BaseDataModel {
  DateTime? parseNullableDateTime(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }
}
