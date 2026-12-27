import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/chats/data/model/chats_model.dart';
import 'package:rides_sharing/features/chats/presentation/controller/chats_controller.dart';
import 'package:rides_sharing/features/rides/presentation/controller/rides_controller.dart';

/// Ride Chat detail page backed by `GET /chats/{chatId}/messages` and
/// `POST /chats/{chatId}/messages` via [ChatsController].
class ChatsPage extends BaseWidget<ChatsController> {
  const ChatsPage({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    final arg = Get.arguments;
    if (arg is! ChatsModel) {
      return baseEmptyState(
        title: 'Conversation unavailable',
        subtitle: 'Select a chat from your inbox to view messages.',
        icon: Iconsax.message_copy,
        actionTitle: 'Go back',
        onAction: () => Get.back(),
      );
    }

    return _ChatThreadView(chat: arg, controller: controller);
  }
}

class _ChatThreadView extends StatefulWidget {
  const _ChatThreadView({required this.chat, required this.controller});

  final ChatsModel chat;
  final ChatsController controller;

  @override
  State<_ChatThreadView> createState() => _ChatThreadViewState();
}

class _ChatThreadViewState extends State<_ChatThreadView> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await widget.controller.fetchMessages(widget.chat.id);
      widget.controller.markAsRead(widget.chat);
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 60), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || widget.controller.isSending.value) return;

    final sent = await widget.controller.sendMessage(widget.chat, text);
    if (sent != null) {
      _inputController.clear();
      _scrollToBottom();
    }
  }

  void _openRideDetails() {
    final chat = widget.chat;
    final rideId = chat.rideId;
    if (rideId == null || rideId <= 0) return;

    // 1. If the conversation explicitly references a booking, open booked details.
    if (chat.bookingId != null && chat.bookingId! > 0) {
      Get.toNamed(AppRoutes.bookedRideDetails, arguments: {'rideId': rideId});
      return;
    }

    // 2. Otherwise inspect RidesController lists if loaded.
    if (Get.isRegistered<RidesController>()) {
      final ridesCtrl = Get.find<RidesController>();
      final publishedMatch = ridesCtrl.myPublishedRides.firstWhereOrNull(
        (r) => r.id == rideId,
      );
      if (publishedMatch != null) {
        Get.toNamed(AppRoutes.publishRideDetails, arguments: publishedMatch);
        return;
      }
      final bookedMatch = ridesCtrl.bookedRides.firstWhereOrNull(
        (b) => b.rideId == rideId || b.resolvedRide?.id == rideId,
      );
      if (bookedMatch != null) {
        Get.toNamed(AppRoutes.bookedRideDetails, arguments: bookedMatch);
        return;
      }
    }

    // 3. Fallback to public ride details by ID.
    Get.toNamed(AppRoutes.rideDetails, arguments: rideId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final accentTextColor = isLight ? cs.tertiary : cs.primary;
    final canPop = Navigator.of(context).canPop();
    final chat = widget.chat;
    final hasAvatar = chat.hasNetworkAvatar;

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
                              ? NetworkImage(chat.avatarUrl!)
                              : null,
                          backgroundColor: cs.secondaryContainer,
                          child: hasAvatar
                              ? null
                              : Text(
                                  chat.initials,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: cs.onSecondaryContainer,
                                  ),
                                ),
                        ),
                        if (chat.isOnline)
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
                            chat.userName,
                            style: textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            chat.isOnline
                                ? '${chat.roleLabel} • Online'
                                : (chat.timeLabel.isNotEmpty
                                      ? '${chat.roleLabel} • ${chat.timeLabel}'
                                      : chat.roleLabel),
                            style: textTheme.bodySmall?.copyWith(
                              color: chat.isOnline
                                  ? AppColors.success
                                  : cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (chat.hasRideId) ...[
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
                  ],
                ),
                if (chat.routeTitle.isNotEmpty ||
                    chat.seatLabel.isNotEmpty) ...[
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
                              chat.routeTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          if (chat.seatLabel.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(
                              chat.seatLabel,
                              style: GoogleFonts.sourceCodePro(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: accentTextColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Messages
          Expanded(
            child: Obx(() {
              final messages = widget.controller.messagesFor(chat.id);
              final isLoading = widget.controller.isLoadingMessages.value;
              final error = widget.controller.messagesError.value;

              if (isLoading && messages.isEmpty) {
                return Center(
                  child: CircularProgressIndicator(color: accentTextColor),
                );
              }

              if (error.isNotEmpty && messages.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Iconsax.warning_2_copy, size: 36, color: cs.error),
                        const SizedBox(height: 8),
                        Text(
                          error,
                          style: textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () =>
                              widget.controller.fetchMessages(chat.id),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(120, 40),
                          ),
                          icon: const Icon(Iconsax.refresh_copy, size: 16),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (messages.isEmpty) {
                return Center(
                  child: Text(
                    'No messages yet. Say hello to ${chat.firstName}!',
                    style: textTheme.bodySmall,
                  ),
                );
              }

              return RefreshIndicator(
                color: accentTextColor,
                onRefresh: () => widget.controller.fetchMessages(chat.id),
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (_, index) {
                    final m = messages[index];
                    final label = m.dateGroupLabel;
                    final prevLabel = index > 0
                        ? messages[index - 1].dateGroupLabel
                        : '';
                    final showDivider = label.isNotEmpty && label != prevLabel;

                    return Column(
                      children: [
                        if (showDivider) ...[
                          Center(
                            child: Container(
                              margin: EdgeInsets.only(
                                top: index == 0 ? 0 : 8,
                                bottom: 14,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(label, style: textTheme.labelSmall),
                            ),
                          ),
                        ],
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _MessageBubble(message: m),
                        ),
                      ],
                    );
                  },
                ),
              );
            }),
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
                          hintText: 'Message ${chat.firstName}...',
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
                            borderSide: BorderSide(
                              color: cs.primary,
                              width: 1.5,
                            ),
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
                  Obx(() {
                    final sending = widget.controller.isSending.value;
                    return Material(
                      color: cs.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: sending ? null : _sendMessage,
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: sending
                              ? Center(
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: cs.onPrimary,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Iconsax.send_1_copy,
                                  color: cs.onPrimary,
                                  size: 20,
                                ),
                        ),
                      ),
                    );
                  }),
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
          crossAxisAlignment: isMine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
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
            if (message.displayTime.isNotEmpty || isMine) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.displayTime.isNotEmpty)
                    Text(message.displayTime, style: textTheme.bodySmall),
                  if (isMine) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.done_all, size: 14, color: accentTextColor),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
