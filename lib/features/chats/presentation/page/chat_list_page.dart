import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/chats/data/model/chats_model.dart';
import 'package:rides_sharing/features/chats/presentation/controller/chats_controller.dart';

/// Inbox tab (index 3) showing the list of ride conversations.
/// Tapping any conversation opens [ChatsPage] with that chat thread.
class ChatListPage extends BaseWidget<ChatsController> {
  const ChatListPage({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  Future<void> _openChat(ChatsModel chat) async {
    controller.markAsRead(chat);
    await Get.toNamed(AppRoutes.chats, arguments: chat);
  }

  @override
  Widget buildBody(BuildContext context) {
    final isLight = theme.brightness == Brightness.light;
    final accentTextColor = isLight ? cs.tertiary : cs.primary;

    return Obx(() {
      final totalUnread = controller.totalUnreadCount;
      final chats = controller.filteredConversations;
      final hasQuery = controller.searchQuery.value.isNotEmpty;
      final isUnreadFilter = controller.unreadOnly.value;

      return Column(
        children: [
          // Header with title, unread badge, search bar & filter chips
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 14,
              left: 16,
              right: 16,
              bottom: 12,
            ),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              border: Border(bottom: BorderSide(color: cs.outlineVariant)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Inbox', style: textTheme.headlineMedium),
                        const SizedBox(height: 2),
                        Text(
                          'Messages with drivers and co-travellers',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if (totalUnread > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: cs.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$totalUnread unread',
                          style: textTheme.labelSmall?.copyWith(
                            color: accentTextColor,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                // Search field
                TextField(
                  controller: controller.searchCtrl.ctrl,
                  onChanged: controller.onSearchChanged,
                  style: textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'Search by name, route, or message',
                    prefixIcon: Icon(
                      Iconsax.search_normal_copy,
                      color: cs.onSurfaceVariant,
                      size: 18,
                    ),
                    suffixIcon: hasQuery
                        ? IconButton(
                            onPressed: () {
                              controller.searchCtrl.clear();
                              controller.onSearchChanged('');
                            },
                            tooltip: 'Clear',
                            icon: Icon(
                              Iconsax.close_circle_copy,
                              color: cs.onSurfaceVariant,
                              size: 18,
                            ),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Filter chips
                Row(
                  children: [
                    _InboxFilterChip(
                      label: 'All (${controller.conversations.length})',
                      selected: !isUnreadFilter,
                      onTap: () => controller.setUnreadOnly(false),
                    ),
                    const SizedBox(width: 8),
                    _InboxFilterChip(
                      label:
                          totalUnread > 0 ? 'Unread ($totalUnread)' : 'Unread',
                      selected: isUnreadFilter,
                      onTap: () => controller.setUnreadOnly(true),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Conversations list or empty state
          Expanded(
            child: controller.isLoadingChats.value &&
                    controller.conversations.isEmpty
                ? baseLoadingState(message: 'Loading conversations...')
                : controller.chatsError.value.isNotEmpty &&
                      controller.conversations.isEmpty
                    ? _ErrorChatsState(
                        message: controller.chatsError.value,
                        onRetry: controller.fetchChats,
                      )
                    : RefreshIndicator(
                        color: accentTextColor,
                        onRefresh: controller.fetchChats,
                        child: chats.isEmpty
                            ? ListView(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                children: [
                                  const SizedBox(height: 60),
                                  _EmptyChatsState(
                                    hasFilters: hasQuery || isUnreadFilter,
                                    isUnreadFilter: isUnreadFilter,
                                    onClearFilters: controller.clearFilters,
                                  ),
                                ],
                              )
                            : ListView.separated(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  14,
                                  16,
                                  24,
                                ),
                                itemCount: chats.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final chat = chats[index];
                                  return _ChatListTile(
                                    chat: chat,
                                    onTap: () => _openChat(chat),
                                  );
                                },
                              ),
                      ),
          ),
        ],
      );
    });
  }
}

class _InboxFilterChip extends StatelessWidget {
  const _InboxFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? cs.primary : cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? cs.primary : cs.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: selected ? cs.onPrimary : cs.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatListTile extends StatelessWidget {
  const _ChatListTile({
    required this.chat,
    required this.onTap,
  });

  final ChatsModel chat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final hasUnread = chat.unreadCount > 0;
    final accentTextColor = isLight ? cs.tertiary : cs.primary;
    final hasAvatar = chat.hasNetworkAvatar;

    return Material(
      color: cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: hasUnread
                  ? cs.primary.withValues(alpha: 0.55)
                  : cs.outlineVariant,
              width: hasUnread ? 1.2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with online indicator
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: cs.secondaryContainer,
                    backgroundImage:
                        hasAvatar ? NetworkImage(chat.avatarUrl!) : null,
                    child: hasAvatar
                        ? null
                        : Text(
                            chat.initials,
                            style: textTheme.titleMedium?.copyWith(
                              color: cs.onSecondaryContainer,
                            ),
                          ),
                  ),
                  if (chat.isOnline)
                    Positioned(
                      right: 1,
                      bottom: 1,
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: cs.surfaceContainerLowest,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),

              // Conversation summary
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name + Timestamp
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  chat.userName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: hasUnread
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (chat.isVerified) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Iconsax.verify,
                                  size: 15,
                                  color: AppColors.success,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          chat.timeLabel,
                          style: textTheme.bodySmall?.copyWith(
                            color: hasUnread
                                ? accentTextColor
                                : cs.onSurfaceVariant,
                            fontWeight:
                                hasUnread ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Route pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.routing_copy,
                            size: 12,
                            color: accentTextColor,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              chat.routeTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Last message + unread badge
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            chat.lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 13.5,
                              fontWeight: hasUnread
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: hasUnread
                                  ? cs.onSurface
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (hasUnread) ...[
                          const SizedBox(width: 8),
                          Container(
                            constraints: const BoxConstraints(
                              minWidth: 22,
                              minHeight: 22,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: cs.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${chat.unreadCount}',
                              style: textTheme.labelSmall?.copyWith(
                                color: cs.onPrimary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorChatsState extends StatelessWidget {
  const _ErrorChatsState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cs.errorContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Iconsax.warning_2_copy,
                  size: 26,
                  color: cs.error,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Could not load conversations',
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                message,
                style: textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(140, 42),
                ),
                icon: const Icon(Iconsax.refresh_copy, size: 18),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyChatsState extends StatelessWidget {
  const _EmptyChatsState({
    required this.hasFilters,
    required this.isUnreadFilter,
    required this.onClearFilters,
  });

  final bool hasFilters;
  final bool isUnreadFilter;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Iconsax.message_copy,
                  size: 26,
                  color: cs.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                hasFilters
                    ? (isUnreadFilter
                        ? 'You are all caught up'
                        : 'No matching conversations')
                    : 'No messages yet',
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                hasFilters
                    ? (isUnreadFilter
                        ? 'No unread messages right now.'
                        : 'Try searching with a different name or route.')
                    : 'Book or publish a ride to start chatting with fellow travellers.',
                style: textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              if (hasFilters) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: onClearFilters,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(140, 42),
                  ),
                  child: const Text('Show all chats'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
