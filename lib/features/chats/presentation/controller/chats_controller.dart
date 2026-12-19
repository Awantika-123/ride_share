import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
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
  final RxList<ChatsModel> conversations = <ChatsModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadSampleChats();
  }

  @override
  void onClose() {
    searchCtrl.dispose();
    replyCtrl.dispose();
    super.onClose();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value.trim().toLowerCase();
  }

  List<ChatsModel> get filteredConversations {
    if (searchQuery.value.isEmpty) return conversations;
    return conversations
        .where(
          (c) =>
              c.userName.toLowerCase().contains(searchQuery.value) ||
              c.routeTitle.toLowerCase().contains(searchQuery.value),
        )
        .toList();
  }

  void markAsRead(ChatsModel chat) {
    final idx = conversations.indexWhere((c) => c.id == chat.id);
    if (idx == -1 || chat.unreadCount == 0) return;
    conversations[idx] = ChatsModel(
      id: chat.id,
      userName: chat.userName,
      routeTitle: chat.routeTitle,
      lastMessage: chat.lastMessage,
      timeLabel: chat.timeLabel,
      unreadCount: 0,
      isOnline: chat.isOnline,
    );
    _syncUnreadBadge();
  }

  void sendQuickReply(ChatsModel chat) {
    final text = replyCtrl.text.trim();
    if (text.isEmpty) return;
    final idx = conversations.indexWhere((c) => c.id == chat.id);
    if (idx != -1) {
      conversations[idx] = ChatsModel(
        id: chat.id,
        userName: chat.userName,
        routeTitle: chat.routeTitle,
        lastMessage: 'You: $text',
        timeLabel: 'Just now',
        unreadCount: 0,
        isOnline: chat.isOnline,
      );
    }
    replyCtrl.clear();
    _syncUnreadBadge();
    Get.back();
    CustomSnackBar.showSuccess(message: 'Message sent to ${chat.userName}');
  }

  void _syncUnreadBadge() {
    if (Get.isRegistered<MainController>()) {
      final total = conversations.fold<int>(0, (sum, c) => sum + c.unreadCount);
      Get.find<MainController>().unreadChatsCount.value = total;
    }
  }

  void _loadSampleChats() {
    conversations.assignAll([
      ChatsModel(
        id: 'CHT-1',
        userName: 'Aarav Sharma',
        routeTitle: 'Lucknow → Delhi • Tomorrow',
        lastMessage: 'I will reach Gomti Nagar pickup point at 6:20 AM.',
        timeLabel: '10:42 AM',
        unreadCount: 2,
        isOnline: true,
      ),
      ChatsModel(
        id: 'CHT-2',
        userName: 'Priya Verma',
        routeTitle: 'Kanpur → Agra • 22 Dec',
        lastMessage: 'Sure, Rawatpur Crossing works for pickup!',
        timeLabel: 'Yesterday',
        unreadCount: 0,
        isOnline: false,
      ),
      ChatsModel(
        id: 'CHT-3',
        userName: 'Rohan Kulkarni',
        routeTitle: 'Mumbai → Pune • 12 Dec',
        lastMessage: 'Thanks for riding with me! Have a great week.',
        timeLabel: '12 Dec',
        unreadCount: 0,
        isOnline: false,
      ),
    ]);
    _syncUnreadBadge();
  }
}
