import 'package:get/get.dart';
import 'package:rides_sharing/base/base_repository.dart';
import 'package:rides_sharing/core/network/api_constants.dart';
import 'package:rides_sharing/core/network/api_services.dart';
import 'package:rides_sharing/features/chats/data/model/chats_model.dart';

abstract class ChatsRepo extends BaseRepository {
  Future<ChatsListResponse> getChats({String? search, bool unreadOnly = false});

  Future<ChatsModel> startChat({required int rideId, required int recipientId});

  Future<List<ChatMessage>> getMessages(
    String chatId, {
    int page = 1,
    int perPage = 50,
  });

  Future<ChatMessage> sendMessage(String chatId, String text);

  Future<int?> markAsRead(String chatId);

  Future<int> getUnreadCount();
}

class ChatsRepoImpl implements ChatsRepo {
  final api = Get.find<ApiServices>();

  @override
  Future<ChatsListResponse> getChats({
    String? search,
    bool unreadOnly = false,
  }) async {
    final response = await api.get(
      ApiConstants.chats,
      queryParameters: <String, dynamic>{
        if (search != null && search.trim().isNotEmpty)
          'search': search.trim(),
        if (unreadOnly) 'unread_only': true,
      },
      isUserRequired: true,
    );

    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to load conversations.',
      );
    }

    if (response.data is Map) {
      return ChatsListResponse.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    }

    if (response.data is List) {
      final items = (response.data as List)
          .whereType<Map>()
          .map((e) => ChatsModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      final totalUnread = items.fold<int>(0, (sum, c) => sum + c.unreadCount);
      return ChatsListResponse(totalUnread: totalUnread, items: items);
    }

    return const ChatsListResponse(totalUnread: 0, items: <ChatsModel>[]);
  }

  @override
  Future<ChatsModel> startChat({
    required int rideId,
    required int recipientId,
  }) async {
    final response = await api.post(
      ApiConstants.chatsStart,
      req: <String, dynamic>{
        'ride_id': rideId,
        'recipient_id': recipientId,
      },
      isUserRequired: true,
    );

    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to start conversation.',
      );
    }

    if (response.data is Map) {
      final map = Map<String, dynamic>.from(response.data as Map);
      final chatMap = map['chat'] is Map
          ? Map<String, dynamic>.from(map['chat'] as Map)
          : map;
      return ChatsModel.fromJson(chatMap);
    }

    throw Exception('Invalid start chat response format.');
  }

  @override
  Future<List<ChatMessage>> getMessages(
    String chatId, {
    int page = 1,
    int perPage = 50,
  }) async {
    final response = await api.get(
      ApiConstants.chatMessages(chatId),
      queryParameters: <String, dynamic>{
        'page': page,
        'per_page': perPage,
      },
      isUserRequired: true,
    );

    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to load messages.',
      );
    }

    final raw = response.data;
    final dynamic items =
        raw is Map ? (raw['items'] ?? raw['messages']) : raw;
    if (items is! List) return <ChatMessage>[];

    return items
        .whereType<Map>()
        .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<ChatMessage> sendMessage(String chatId, String text) async {
    final response = await api.post(
      ApiConstants.chatMessages(chatId),
      req: <String, dynamic>{'text': text},
      isUserRequired: true,
    );

    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to send message.',
      );
    }

    if (response.data is Map) {
      final map = Map<String, dynamic>.from(response.data as Map);
      final msgMap = map['message'] is Map
          ? Map<String, dynamic>.from(map['message'] as Map)
          : map;
      return ChatMessage.fromJson(msgMap);
    }

    return ChatMessage(
      text: text,
      isMine: true,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<int?> markAsRead(String chatId) async {
    final response = await api.post(
      ApiConstants.chatRead(chatId),
      isUserRequired: true,
    );

    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to mark messages as read.',
      );
    }

    if (response.data is Map && response.data['total_unread'] != null) {
      return int.tryParse(response.data['total_unread'].toString());
    }
    return null;
  }

  @override
  Future<int> getUnreadCount() async {
    final response = await api.get(
      ApiConstants.chatsUnreadCount,
      isUserRequired: true,
    );

    if (!response.status) {
      return 0;
    }

    final raw = response.data;
    if (raw is Map) {
      final val = raw['total_unread'] ?? raw['unread_count'] ?? raw['count'];
      return int.tryParse(val?.toString() ?? '') ?? 0;
    }
    return int.tryParse(raw?.toString() ?? '') ?? 0;
  }
}
