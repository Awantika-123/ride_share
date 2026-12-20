import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/components/app_text_fields.dart';
import 'package:rides_sharing/core/utils/app_assets.dart';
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
  final RxList<ChatsModel> conversations = <ChatsModel>[].obs;
  final RxMap<String, List<ChatMessage>> messagesByChat =
      <String, List<ChatMessage>>{}.obs;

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

  void sendMessage(ChatsModel chat, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final existing = List<ChatMessage>.from(messagesByChat[chat.id] ?? const []);
    existing.add(
      ChatMessage(text: trimmed, time: 'Just now', isMine: true),
    );
    messagesByChat[chat.id] = existing;
    messagesByChat.refresh();

    final idx = conversations.indexWhere((c) => c.id == chat.id);
    if (idx != -1) {
      final updated = conversations[idx].copyWith(
        lastMessage: 'You: $trimmed',
        timeLabel: 'Just now',
        unreadCount: 0,
      );
      conversations.removeAt(idx);
      conversations.insert(0, updated);
    }
    _syncUnreadBadge();
  }

  void markAsRead(ChatsModel chat) {
    final idx = conversations.indexWhere((c) => c.id == chat.id);
    if (idx == -1 || conversations[idx].unreadCount == 0) return;
    conversations[idx] = conversations[idx].copyWith(unreadCount: 0);
    _syncUnreadBadge();
  }

  void sendQuickReply(ChatsModel chat) {
    final text = replyCtrl.text.trim();
    if (text.isEmpty) return;
    sendMessage(chat, text);
    replyCtrl.clear();
    Get.back();
    CustomSnackBar.showSuccess(message: 'Message sent to ${chat.userName}');
  }

  void _syncUnreadBadge() {
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().unreadChatsCount.value = totalUnreadCount;
    }
  }

  void _loadSampleChats() {
    conversations.assignAll([
      ChatsModel(
        id: 'CHT-1',
        userName: 'Rohit Verma',
        routeTitle: 'Lucknow → New Delhi • Today 06:30',
        lastMessage:
            'Hi Awantika! I will be at Charbagh Metro gate 2 by 06:20 AM.',
        timeLabel: '06:05 AM',
        unreadCount: 2,
        isOnline: true,
        avatarAsset: AppAssets.driverRohit,
        roleLabel: 'Verified driver',
        seatLabel: '1 seat',
        rideIndex: 0,
      ),
      ChatsModel(
        id: 'CHT-2',
        userName: 'Priya Nair',
        routeTitle: 'Lucknow → New Delhi • Sat 07:15',
        lastMessage: 'Sure, Gomti Nagar Wave Mall pickup works for me!',
        timeLabel: 'Yesterday',
        unreadCount: 1,
        isOnline: true,
        avatarAsset: AppAssets.driverPriya,
        roleLabel: 'Verified driver',
        seatLabel: '2 seats',
        rideIndex: 1,
      ),
      ChatsModel(
        id: 'CHT-3',
        userName: 'Vikram Singh',
        routeTitle: 'Lucknow → New Delhi • Sun 09:00',
        lastMessage: 'Luggage space is plenty, see you at Alambagh Nahariya.',
        timeLabel: '17 Dec',
        unreadCount: 0,
        isOnline: false,
        avatarAsset: AppAssets.driverVikram,
        roleLabel: 'Verified driver',
        seatLabel: '1 seat',
        rideIndex: 2,
      ),
      ChatsModel(
        id: 'CHT-4',
        userName: 'Aarav Sharma',
        routeTitle: 'Kanpur → Agra • 12 Dec',
        lastMessage: 'Thanks for riding with me! Have a great week.',
        timeLabel: '12 Dec',
        unreadCount: 0,
        isOnline: false,
        avatarAsset: AppAssets.userAarav,
        roleLabel: 'Co-traveller',
        seatLabel: '1 seat',
        rideIndex: 0,
      ),
    ]);

    messagesByChat.assignAll({
      'CHT-1': const [
        ChatMessage(
          text:
              'Hi Awantika! I will be at Charbagh Metro gate 2 by 06:20 AM. White Hyundai Creta (UP 32 JB 8842).',
          time: '06:05 AM',
          isMine: false,
        ),
        ChatMessage(
          text:
              'Sounds great Rohit, I am already near Charbagh with one small backpack. See you in 10 mins!',
          time: '06:08 AM',
          isMine: true,
        ),
      ],
      'CHT-2': const [
        ChatMessage(
          text: 'Hello! Can you confirm if Wave Mall pickup is convenient?',
          time: 'Yesterday',
          isMine: true,
        ),
        ChatMessage(
          text: 'Sure, Gomti Nagar Wave Mall pickup works for me!',
          time: 'Yesterday',
          isMine: false,
        ),
      ],
      'CHT-3': const [
        ChatMessage(
          text: 'Hi Vikram, I have one medium trolley bag. Is that okay?',
          time: '17 Dec',
          isMine: true,
        ),
        ChatMessage(
          text: 'Luggage space is plenty, see you at Alambagh Nahariya.',
          time: '17 Dec',
          isMine: false,
        ),
      ],
      'CHT-4': const [
        ChatMessage(
          text: 'Thanks for riding with me! Have a great week.',
          time: '12 Dec',
          isMine: false,
        ),
      ],
    });

    _syncUnreadBadge();
  }
}
