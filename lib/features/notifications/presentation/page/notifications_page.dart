import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/features/notifications/data/model/notification_model.dart';
import 'package:rides_sharing/features/notifications/presentation/controller/notifications_controller.dart';

class NotificationsPage extends BaseWidget<NotificationsController> {
  const NotificationsPage({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    final isLight = theme.brightness == Brightness.light;
    final accentColor = isLight ? cs.tertiary : cs.primary;

    return Obx(() {
      final list = controller.items;
      final isLoading = controller.isLoadingNotifications.value;
      final error = controller.errorMessage.value;
      final unread = controller.unreadCount.value;

      return Column(
        children: [
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              left: 8,
              right: 12,
              bottom: 10,
            ),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              border: Border(bottom: BorderSide(color: cs.outlineVariant)),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Get.back(),
                  tooltip: 'Back',
                  icon: Icon(
                    Iconsax.arrow_left_2_copy,
                    color: cs.onSurface,
                    size: 22,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Notifications', style: textTheme.titleLarge),
                      if (unread > 0)
                        Text('$unread unread', style: textTheme.bodySmall),
                    ],
                  ),
                ),
                if (unread > 0)
                  TextButton(
                    onPressed: controller.isMarkingAll.value
                        ? null
                        : controller.markAllRead,
                    style: TextButton.styleFrom(foregroundColor: accentColor),
                    child: const Text('Mark all read'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: isLoading && list.isEmpty
                ? baseLoadingState(message: 'Loading notifications...')
                : error.isNotEmpty && list.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Iconsax.warning_2_copy,
                                size: 36,
                                color: cs.error,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                error,
                                style: textTheme.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: controller.fetchNotifications,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(120, 40),
                                ),
                                icon: const Icon(
                                  Iconsax.refresh_copy,
                                  size: 16,
                                ),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        color: accentColor,
                        onRefresh: controller.fetchNotifications,
                        child: list.isEmpty
                            ? ListView(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                children: [
                                  const SizedBox(height: 80),
                                  baseEmptyState(
                                    title: 'No notifications yet',
                                    subtitle:
                                        'Updates about your rides and bookings will appear here.',
                                    icon: Iconsax.notification_copy,
                                  ),
                                ],
                              )
                            : ListView.separated(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.all(16),
                                itemCount: list.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, index) {
                                  final item = list[index];
                                  return _NotificationTile(
                                    item: item,
                                    accentColor: accentColor,
                                    onTap: () =>
                                        controller.openNotification(item),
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

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.item,
    required this.accentColor,
    required this.onTap,
  });

  final NotificationModel item;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final unread = !item.isRead;

    return Material(
      color: unread
          ? cs.secondaryContainer.withValues(alpha: 0.45)
          : cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: unread
                  ? cs.primary.withValues(alpha: 0.45)
                  : cs.outlineVariant,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: unread ? cs.primary : cs.surfaceContainerLow,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Iconsax.notification_copy,
                  size: 18,
                  color: unread ? cs.onPrimary : cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.displayTitle,
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: unread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.timeLabel.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            item.timeLabel,
                            style: textTheme.bodySmall?.copyWith(
                              color: unread ? accentColor : cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (item.body.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.body,
                        style: textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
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
