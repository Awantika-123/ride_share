import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/components/app_text_fields.dart';
import 'package:rides_sharing/features/chats/data/model/chats_model.dart';
import 'package:rides_sharing/features/chats/data/repo/chats_repo.dart';
import 'package:rides_sharing/features/main/presentation/controller/main_controller.dart';

class ChatsController extends BaseController {
  ChatsController({required this.repo});

  final ChatsRepo repo;

  final searchCtrl = AppTextFieldController();
  final replyCtrl = AppTextFieldController();

  final RxString searchQuery = ''.obs;
  final RxBool unreadOnly = false.obs;
  final RxBool isLoadingChats = false.obs;
  final RxBool isLoadingMessages = false.obs;
  final RxBool isSending = false.obs;
  final RxString chatsError = ''.obs;
  final RxString messagesError = ''.obs;

  final RxList<ChatsModel> conversations = <ChatsModel>[].obs;
  final RxMap<String, List<ChatMessage>> messagesByChat =
      <String, List<ChatMessage>>{}.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (session.isLoggedIn) {
        fetchChats();
      }
    });
  }

  @override
  void onClose() {
    searchCtrl.dispose();
    replyCtrl.dispose();
    super.onClose();
  }

  int get totalUnreadCount =>
      conversations.fold<int>(0, (sum, c) => sum + c.unreadCount);

  void onSearchChanged(String value) {
    searchQuery.value = value.trim().toLowerCase();
  }

  void setUnreadOnly(bool value) {
    unreadOnly.value = value;
  }

  void clearFilters() {
    searchCtrl.clear();
    searchQuery.value = '';
    unreadOnly.value = false;
  }

  List<ChatsModel> get filteredConversations {
    return conversations.where((c) {
      if (unreadOnly.value && c.unreadCount == 0) return false;
      if (searchQuery.value.isEmpty) return true;
      final q = searchQuery.value;
      return c.userName.toLowerCase().contains(q) ||
          c.routeTitle.toLowerCase().contains(q) ||
          c.lastMessage.toLowerCase().contains(q);
    }).toList();
  }

  List<ChatMessage> messagesFor(String chatId) {
    return List<ChatMessage>.from(messagesByChat[chatId] ?? const []);
  }

  Future<void> fetchChats() async {
    isLoadingChats.value = true;
    chatsError.value = '';
    try {
      final result = await repo.getChats();
      conversations.assignAll(result.items);
      _syncUnreadBadge(overrideCount: result.totalUnread);
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      chatsError.value =
          msg.isNotEmpty ? msg : 'Could not load conversations.';
      printMessage('⚠️ fetchChats error: ${chatsError.value}');
    } finally {
      isLoadingChats.value = false;
    }
  }

  Future<void> fetchUnreadCount() async {
    try {
      final count = await repo.getUnreadCount();
      _syncUnreadBadge(overrideCount: count);
    } on Exception catch (e) {
      printMessage('⚠️ fetchUnreadCount error: $e');
    }
  }

  Future<void> fetchMessages(String chatId) async {
    if (chatId.isEmpty) return;
    isLoadingMessages.value = true;
    messagesError.value = '';
    try {
      final items = await repo.getMessages(chatId);
      messagesByChat[chatId] = items;
      messagesByChat.refresh();
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      messagesError.value = msg.isNotEmpty ? msg : 'Could not load messages.';
      printMessage('⚠️ fetchMessages($chatId) error: ${messagesError.value}');
    } finally {
      isLoadingMessages.value = false;
    }
  }

  Future<ChatMessage?> sendMessage(ChatsModel chat, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || isSending.value) return null;

    isSending.value = true;
    try {
      final sent = await repo.sendMessage(chat.id, trimmed);
      final existing = List<ChatMessage>.from(
        messagesByChat[chat.id] ?? const [],
      );
      existing.add(sent);
      messagesByChat[chat.id] = existing;
      messagesByChat.refresh();

      final idx = conversations.indexWhere((c) => c.id == chat.id);
      if (idx != -1) {
        final updated = conversations[idx].copyWith(
          lastMessage: 'You: ${sent.text}',
          timeLabel: sent.displayTime,
          unreadCount: 0,
        );
        conversations.removeAt(idx);
        conversations.insert(0, updated);
      }
      _syncUnreadBadge();
      return sent;
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Failed to send message.',
      );
      return null;
    } finally {
      isSending.value = false;
    }
  }

  Future<void> markAsRead(ChatsModel chat) async {
    final idx = conversations.indexWhere((c) => c.id == chat.id);
    if (idx != -1 && conversations[idx].unreadCount > 0) {
      conversations[idx] = conversations[idx].copyWith(unreadCount: 0);
      _syncUnreadBadge();
    }

    try {
      final serverUnread = await repo.markAsRead(chat.id);
      if (serverUnread != null) {
        _syncUnreadBadge(overrideCount: serverUnread);
      }
    } on Exception catch (e) {
      printMessage('⚠️ markAsRead error: $e');
    }
  }

  Future<ChatsModel?> startChat({
    required int rideId,
    required int recipientId,
  }) async {
    try {
      final chat = await repo.startChat(
        rideId: rideId,
        recipientId: recipientId,
      );
      final existingIdx = conversations.indexWhere((c) => c.id == chat.id);
      if (existingIdx == -1) {
        conversations.insert(0, chat);
      } else {
        conversations[existingIdx] = chat;
      }
      return chat;
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Could not open conversation.',
      );
      return null;
    }
  }

  void _syncUnreadBadge({int? overrideCount}) {
    if (!Get.isRegistered<MainController>()) return;
    final count = overrideCount ?? totalUnreadCount;
    final mainCtrl = Get.find<MainController>();
    if (mainCtrl.unreadChatsCount.value == count) return;

    final phase = WidgetsBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Get.isRegistered<MainController>()) {
          Get.find<MainController>().unreadChatsCount.value = count;
        }
      });
    } else {
      mainCtrl.unreadChatsCount.value = count;
    }
  }
}
