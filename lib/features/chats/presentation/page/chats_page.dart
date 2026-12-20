import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/core/utils/app_assets.dart';
import 'package:rides_sharing/features/chats/data/model/chats_model.dart';
import 'package:rides_sharing/features/chats/presentation/controller/chats_controller.dart';
import 'package:rides_sharing/features/rides/data/model/safar_ride_data.dart';

/// SafarShare Screen 7: Ride Chat detail page (opened from [ChatListPage]).
class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late final ChatsModel _chat;
  ChatsController? _controller;
  late List<ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is ChatsModel) {
      _chat = arg;
    } else {
      _chat = ChatsModel(
        id: 'CHT-1',
        userName: 'Rohit Verma',
        routeTitle: 'Lucknow → New Delhi • Today 06:30',
        lastMessage:
            'Hi Awantika! I will be at Charbagh Metro gate 2 by 06:20 AM.',
        timeLabel: '06:05 AM',
        unreadCount: 0,
        isOnline: true,
        avatarAsset: AppAssets.driverRohit,
        roleLabel: 'Verified driver',
        seatLabel: '1 seat',
        rideIndex: 0,
      );
    }

    if (Get.isRegistered<ChatsController>()) {
      _controller = Get.find<ChatsController>();
      _messages = _controller!.messagesFor(_chat.id);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller?.markAsRead(_chat);
      });
    } else {
      _messages = const [];
    }

    if (_messages.isEmpty) {
      _messages = [
        ChatMessage(
          text: _chat.lastMessage,
          time: _chat.timeLabel,
          isMine: false,
        ),
      ];
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _inputController.clear();
      if (_controller != null) {
        _controller!.sendMessage(_chat, text);
        _messages = _controller!.messagesFor(_chat.id);
      } else {
        _messages = [
          ..._messages,
          ChatMessage(text: text, time: 'Just now', isMine: true),
        ];
      }
    });

    Future.delayed(const Duration(milliseconds: 50), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _openRideDetails() {
    final rides = SafarShareData.availableRides;
    final idx = _chat.rideIndex;
    final ride =
        (idx != null && idx >= 0 && idx < rides.length) ? rides[idx] : rides.first;
    Get.toNamed(AppRoutes.rideDetails, arguments: ride);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final accentTextColor = isLight ? cs.tertiary : cs.primary;
    final canPop = Navigator.of(context).canPop();
    final hasAvatar =
        _chat.avatarAsset != null && _chat.avatarAsset!.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          // Header with ride context
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 10,
              left: canPop ? 6 : 16,
              right: 16,
              bottom: 10,
            ),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              border: Border(bottom: BorderSide(color: cs.outlineVariant)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    if (canPop)
                      IconButton(
                        onPressed: () => Get.back(),
                        tooltip: 'Back',
                        icon: Icon(
                          Iconsax.arrow_left_2_copy,
                          color: cs.onSurface,
                          size: 22,
                        ),
                      ),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: hasAvatar
                              ? AssetImage(_chat.avatarAsset!)
                              : null,
                          backgroundColor: cs.secondaryContainer,
                          child: hasAvatar
                              ? null
                              : Text(
                                  _chat.initials,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: cs.onSecondaryContainer,
                                  ),
                                ),
                        ),
                        if (_chat.isOnline)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: cs.surfaceContainerLowest,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _chat.userName,
                            style: textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            _chat.isOnline
                                ? '${_chat.roleLabel} • Online'
                                : '${_chat.roleLabel} • Last seen ${_chat.timeLabel}',
                            style: textTheme.bodySmall?.copyWith(
                              color: _chat.isOnline
                                  ? AppColors.success
                                  : cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: cs.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: _openRideDetails,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          child: Text(
                            'View ride',
                            style: textTheme.labelMedium?.copyWith(
                              color: cs.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: EdgeInsets.only(left: canPop ? 10 : 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _chat.routeTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _chat.seatLabel,
                          style: GoogleFonts.sourceCodePro(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: accentTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Messages
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text('Today', style: textTheme.labelSmall),
                  ),
                ),
                const SizedBox(height: 16),
                ..._messages.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _MessageBubble(message: m),
                  ),
                ),
              ],
            ),
          ),

          // Composer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              border: Border(top: BorderSide(color: cs.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: TextField(
                        controller: _inputController,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        style: textTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText: 'Message ${_chat.firstName}...',
                          fillColor: cs.surfaceContainerLow,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: BorderSide(color: cs.outlineVariant),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: BorderSide(color: cs.outlineVariant),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide:
                                BorderSide(color: cs.primary, width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: cs.primary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _sendMessage,
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Iconsax.send_1_copy,
                          color: cs.onPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final accentTextColor = isLight ? cs.tertiary : cs.primary;
    final isMine = message.isMine;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMine ? cs.primary : cs.surfaceContainerLowest,
                border: isMine ? null : Border.all(color: cs.outlineVariant),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(isMine ? 18 : 6),
                  topRight: Radius.circular(isMine ? 6 : 18),
                  bottomLeft: const Radius.circular(18),
                  bottomRight: const Radius.circular(18),
                ),
              ),
              child: Text(
                message.text,
                style: textTheme.bodyMedium?.copyWith(
                  color: isMine ? cs.onPrimary : cs.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message.time, style: textTheme.bodySmall),
                if (isMine) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.done_all, size: 14, color: accentTextColor),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
