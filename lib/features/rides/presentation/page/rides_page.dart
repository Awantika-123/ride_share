import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/main/presentation/controller/main_controller.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';
import 'package:rides_sharing/features/rides/presentation/controller/rides_controller.dart';
import 'package:rides_sharing/features/rides/presentation/widgets/rides_loading_skeleton.dart';
import 'package:rides_sharing/features/trips/data/model/trips_model.dart';

/// Your Rides tab dynamically powered by `GET /bookings/my` (Booked) and
/// `GET /my-rides` (Published) via [RidesController].
class RidesPage extends BaseWidget<RidesController> {
  const RidesPage({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    final isLight = theme.brightness == Brightness.light;
    final accentColor = isLight ? cs.tertiary : cs.primary;

    return Obx(() {
      final selectedTab = controller.selectedTab.value;
      final bookedCount = controller.bookedRides.length;
      final publishedCount = controller.myPublishedRides.length;
      final upcomingCount = controller.upcomingCount;

      return Column(
        children: [
          // Header & Tabs
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 14,
              left: 16,
              right: 16,
            ),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              border: Border(bottom: BorderSide(color: cs.outlineVariant)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Your rides', style: textTheme.headlineMedium),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$upcomingCount upcoming',
                        style: textTheme.labelSmall?.copyWith(
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _TabButton(
                        label: 'Booked ($bookedCount)',
                        selected: selectedTab == 0,
                        onTap: () => controller.selectTab(0),
                      ),
                    ),
                    Expanded(
                      child: _TabButton(
                        label: 'Published ($publishedCount)',
                        selected: selectedTab == 1,
                        onTap: () => controller.selectTab(1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: selectedTab == 0
                ? _buildBookedTab(accentColor)
                : _buildPublishedTab(accentColor),
          ),
        ],
      );
    });
  }

  Widget _buildBookedTab(Color accentColor) {
    if (controller.isLoadingBooked.value) {
      return const RidesLoadingSkeleton(itemCount: 3);
    }

    if (controller.bookedError.value.isNotEmpty) {
      return _ErrorCard(
        title: 'Could not load bookings',
        message: controller.bookedError.value,
        onRetry: controller.fetchMyBookings,
      );
    }

    if (controller.bookedRides.isEmpty) {
      return RefreshIndicator(
        color: accentColor,
        onRefresh: controller.fetchMyBookings,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 80),
            baseEmptyState(
              title: 'No booked rides yet',
              subtitle: 'Search intercity routes and book a seat to see your trips here.',
              icon: Iconsax.car_copy,
              actionTitle: 'Search rides',
              onAction: () {
                if (Get.isRegistered<MainController>()) {
                  Get.find<MainController>().goToSearch();
                }
              },
            ),
          ],
        ),
      );
    }

    final upcoming = controller.upcomingBookedRides;
    final past = controller.pastBookedRides;

    return RefreshIndicator(
      color: accentColor,
      onRefresh: controller.fetchMyBookings,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...upcoming.map(
            (trip) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _BookedRideCard(
                trip: trip,
                isOpeningChat: controller.openingChatBookingId.value == trip.id,
                onMessageTap: () => controller.openChatForBooking(trip),
              ),
            ),
          ),
          if (past.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Past rides',
              style: textTheme.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ...past.map(
              (trip) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _PastRideCard(trip: trip, accentColor: accentColor),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPublishedTab(Color accentColor) {
    if (controller.isLoadingPublished.value) {
      return const RidesLoadingSkeleton(itemCount: 3);
    }

    if (controller.publishedError.value.isNotEmpty) {
      return _ErrorCard(
        title: 'Could not load published rides',
        message: controller.publishedError.value,
        onRetry: controller.fetchMyPublishedRides,
      );
    }

    if (controller.myPublishedRides.isEmpty) {
      return RefreshIndicator(
        color: accentColor,
        onRefresh: controller.fetchMyPublishedRides,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 80),
            baseEmptyState(
              title: 'No published rides yet',
              subtitle:
                  'Share empty seats on your next trip to split travel costs.',
              icon: Iconsax.routing_copy,
              actionTitle: 'Publish a ride',
              onAction: () {
                if (Get.isRegistered<MainController>()) {
                  Get.find<MainController>().goToPublish();
                }
              },
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: accentColor,
      onRefresh: controller.fetchMyPublishedRides,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.myPublishedRides.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, index) {
          final ride = controller.myPublishedRides[index];
          return _PublishedRideCard(
            ride: ride,
            accentColor: accentColor,
            processingRequestId: controller.processingRequestId.value,
            onTap: () =>
                Get.toNamed(AppRoutes.publishRideDetails, arguments: ride),
            onAccept: (req) => controller.acceptRequest(ride, req),
            onDecline: (req) => controller.declineRequest(ride, req),
          );
        },
      ),
    );
  }
}

class _BookedRideCard extends StatelessWidget {
  const _BookedRideCard({
    required this.trip,
    required this.isOpeningChat,
    required this.onMessageTap,
  });

  final TripsModel trip;
  final bool isOpeningChat;
  final VoidCallback onMessageTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final badgeColor = trip.isConfirmed
        ? AppColors.success
        : (trip.isPending ? AppColors.warning : cs.error);

    return Material(
      color: cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Get.toNamed(AppRoutes.bookedRideDetails, arguments: trip),
        child: Container(
          padding: const EdgeInsets.all(12).copyWith(bottom: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          trip.isConfirmed
                              ? Iconsax.tick_circle
                              : Iconsax.clock_copy,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          trip.statusLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    trip.codeLabel,
                    style: GoogleFonts.sourceCodePro(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      trip.routeTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(trip.fareLabel, style: textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 4),
              Text(trip.metaLabel, style: textTheme.bodySmall),
              const SizedBox(height: 12),
              Divider(color: cs.outlineVariant, height: 1),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundImage: trip.driverHasNetworkAvatar
                              ? NetworkImage(trip.driverAvatarUrl!)
                              : null,
                          backgroundColor: cs.secondaryContainer,
                          child: trip.driverHasNetworkAvatar
                              ? null
                              : Text(
                                  trip.driverInitials,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: cs.onSecondaryContainer,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Driver: ${trip.driverDisplayName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: isOpeningChat ? null : onMessageTap,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: isOpeningChat
                        ? SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: cs.primary,
                            ),
                          )
                        : const Text('Message'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PastRideCard extends StatelessWidget {
  const _PastRideCard({required this.trip, required this.accentColor});

  final TripsModel trip;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Get.toNamed(AppRoutes.bookedRideDetails, arguments: trip),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.routeTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(trip.pastMetaLabel, style: textTheme.bodySmall),
                  ],
                ),
              ),
              if (trip.isCompleted)
                Text(
                  'Rate 5★',
                  style: textTheme.labelMedium?.copyWith(color: accentColor),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PublishedRideCard extends StatelessWidget {
  const _PublishedRideCard({
    required this.ride,
    required this.accentColor,
    required this.processingRequestId,
    required this.onTap,
    required this.onAccept,
    required this.onDecline,
  });

  final RidesModel ride;
  final Color accentColor;
  final String processingRequestId;
  final VoidCallback onTap;
  final ValueChanged<RideBookingRequestModel> onAccept;
  final ValueChanged<RideBookingRequestModel> onDecline;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (ride.statusLabel.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: ride.status.toLowerCase() == 'upcoming'
                            ? AppColors.success
                            : cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        ride.statusLabel,
                        style: TextStyle(
                          color: ride.status.toLowerCase() == 'upcoming'
                              ? Colors.white
                              : cs.onSurfaceVariant,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      ride.instantBooking ? 'Instant' : 'Approval',
                      style: textTheme.labelSmall?.copyWith(
                        color: cs.onSecondaryContainer,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    ride.priceLabel,
                    style: textTheme.titleMedium?.copyWith(color: accentColor),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(ride.routeTitle, style: textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(ride.publishedMeta, style: textTheme.bodySmall),
              if (ride.vehicle.displayWithColor.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Iconsax.car_copy,
                      size: 14,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        ride.vehicle.displayWithColor,
                        style: textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (ride.vehicle.registrationNumber.isNotEmpty) ...[
                      Text(' • ', style: textTheme.bodySmall),
                      Text(
                        ride.vehicle.registrationNumber,
                        style: GoogleFonts.sourceCodePro(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _CountBadge(
                    icon: Iconsax.clock_copy,
                    label: ride.pendingRequestsLabel,
                    color: ride.hasPendingRequests
                        ? AppColors.warning
                        : cs.onSurfaceVariant,
                  ),
                  _CountBadge(
                    icon: Iconsax.tick_circle,
                    label: ride.confirmedBookingsLabel,
                    color: ride.confirmedBookingsCount > 0
                        ? AppColors.success
                        : cs.onSurfaceVariant,
                  ),
                  _CountBadge(
                    icon: Iconsax.people_copy,
                    label: ride.occupancyLabel,
                    color: cs.onSurfaceVariant,
                  ),
                ],
              ),
              ...ride.bookingRequests.map((req) {
                final isBusy = processingRequestId == req.id;

                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                '${req.isPending ? 'New request' : 'Request'} • ${req.passengerName}',
                                style: textTheme.labelMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              req.requestSummary,
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.warning,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (req.isPending)
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: isBusy
                                      ? null
                                      : () => onAccept(req),
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(0, 40),
                                  ),
                                  child: isBusy
                                      ? SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: cs.onPrimary,
                                          ),
                                        )
                                      : const Text('Accept'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: isBusy
                                      ? null
                                      : () => onDecline(req),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 40),
                                    foregroundColor: cs.onSurface,
                                    backgroundColor: cs.surfaceContainerLowest,
                                  ),
                                  child: const Text('Decline'),
                                ),
                              ),
                            ],
                          )
                        else
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: req.isAccepted
                                  ? AppColors.success.withValues(alpha: 0.12)
                                  : cs.errorContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              req.isAccepted
                                  ? 'Request accepted'
                                  : 'Request declined',
                              style: textTheme.labelMedium?.copyWith(
                                color: req.isAccepted
                                    ? AppColors.success
                                    : cs.error,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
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
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: cs.errorContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(Iconsax.warning_2_copy, size: 24, color: cs.error),
              ),
              const SizedBox(height: 12),
              Text(title, style: textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                message,
                style: textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onRetry,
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

class _CountBadge extends StatelessWidget {
  const _CountBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: cs.onSurface,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final activeColor = isLight ? cs.tertiary : cs.primary;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? cs.primary : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: selected ? activeColor : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
