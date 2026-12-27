import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';
import 'package:rides_sharing/features/rides/presentation/controller/booked_ride_detail_controller.dart';
import 'package:rides_sharing/features/rides/presentation/widgets/route_map_webview.dart';
import 'package:rides_sharing/features/trips/data/model/trips_model.dart';

/// Booked Ride Detail page powered by `GET /rides/{id}` via
/// [BookedRideDetailController] and [BookedRideDetailBinding].
class BookedRideDetailPage extends BaseWidget<BookedRideDetailController> {
  const BookedRideDetailPage({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    final isLight = theme.brightness == Brightness.light;
    final accentColor = isLight ? cs.tertiary : cs.primary;

    return Obx(() {
      final ride = controller.ride.value;
      final booking = controller.booking.value;

      if (ride == null) {
        if (controller.isRefreshing.value) {
          return baseLoadingState(message: 'Loading ride details...');
        }
        return baseEmptyState(
          title: 'Ride unavailable',
          subtitle: controller.errorMessage.value.isNotEmpty
              ? controller.errorMessage.value
              : 'Could not load this booked ride.',
          icon: Iconsax.car_copy,
          actionTitle: 'Retry',
          onAction: controller.refreshDetails,
        );
      }

      final stops = ride.timelineStops;
      final driver = ride.driver;
      final vehicle = ride.vehicle;

      return Column(
        children: [
          // Contextual Header
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              left: 8,
              right: 8,
              bottom: 8,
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
                  icon: baseIcon(
                    Iconsax.arrow_left_2_copy,
                    size: 22,
                    color: cs.onSurface,
                  )!,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ride.routeTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium,
                      ),
                      if (ride.headerSubtitle.isNotEmpty)
                        Text(ride.headerSubtitle, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                if (controller.isRefreshing.value)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: accentColor,
                      ),
                    ),
                  )
                else
                  IconButton(
                    onPressed: controller.shareRide,
                    tooltip: 'Share ride',
                    icon: baseIcon(
                      Iconsax.export_3_copy,
                      size: 20,
                      color: cs.onSurfaceVariant,
                    )!,
                  ),
              ],
            ),
          ),

          // Scrollable content
          Expanded(
            child: RefreshIndicator(
              color: accentColor,
              onRefresh: controller.refreshDetails,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  if (ride.hasCancellationReason) ...[
                    _BannerCard(
                      icon: Iconsax.warning_2_copy,
                      color: cs.error,
                      background: cs.errorContainer,
                      foreground: cs.onErrorContainer,
                      title: 'Ride cancelled',
                      message: ride.cancellationReason!,
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (booking != null) ...[
                    _BookingSummaryCard(
                      booking: booking,
                      accentColor: accentColor,
                      onCopyCode: controller.copyBookingCode,
                      onCancelTap:
                          (booking.isPending || booking.isConfirmed)
                              ? () => _confirmCancelBooking(context)
                              : null,
                      onRateTap: booking.isCompleted
                          ? () => _openRatingDialog(context, accentColor)
                          : null,
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Interactive Map using API route_points
                  RouteMapWebView(
                    stops: stops,
                    routePoints: ride.routePoints,
                    height: 215,
                    routeLabel: ride.viaLabel,
                    onOpenExternalMap: controller.openInGoogleMaps,
                  ),
                  const SizedBox(height: 16),

                  // Ride Meta Chips Row
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (ride.statusLabel.isNotEmpty)
                        _MetaPill(
                          icon: Iconsax.status_copy,
                          label: ride.statusLabel,
                          color: _rideStatusColor(ride.status, cs),
                        ),
                      if (ride.instantBooking)
                        _MetaPill(
                          icon: Iconsax.flash_1_copy,
                          label: 'Instant booking',
                          color: accentColor,
                        ),
                      _MetaPill(
                        icon: Iconsax.people_copy,
                        label: '${ride.availableSeats}/${ride.totalSeats} seats left',
                        color: cs.onSurfaceVariant,
                      ),
                      if (ride.distanceLabel.isNotEmpty)
                        _MetaPill(
                          icon: Iconsax.routing_copy,
                          label: ride.distanceLabel,
                          color: cs.onSurfaceVariant,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Route & Stopovers Timeline Card
                  _RouteTimelineCard(stops: stops, ride: ride),
                  const SizedBox(height: 16),

                  // Driver Card
                  _DriverCard(
                    driver: driver,
                    accentColor: accentColor,
                    onChatTap: controller.openChatWithDriver,
                  ),
                  const SizedBox(height: 16),

                  // Vehicle & Amenities Card
                  _VehicleCard(vehicle: vehicle, accentColor: accentColor),

                  if (ride.instructions.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _InstructionsCard(
                      instructions: ride.instructions,
                      accentColor: accentColor,
                    ),
                  ],

                  const SizedBox(height: 16),
                  _DriverReviewsCard(
                    reviews: ride.driverReviews,
                    accentColor: accentColor,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          // Sticky Bottom Action Bar
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.of(context).padding.bottom > 0
                  ? MediaQuery.of(context).padding.bottom + 4
                  : 12,
            ),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              border: Border(top: BorderSide(color: cs.outlineVariant)),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      booking != null ? 'Total fare' : 'Price per seat',
                      style: textTheme.bodySmall,
                    ),
                    Text(
                      booking != null ? booking.fareLabel : ride.priceLabel,
                      style: textTheme.headlineMedium,
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: baseButton(
                          'Directions',
                          isOutlined: true,
                          onTap: controller.openInGoogleMaps,
                          icon: baseIcon(
                            Iconsax.routing_copy,
                            size: 18,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: baseButton(
                          'Chat',
                          isLoading: controller.isOpeningChat.value,
                          onTap: controller.openChatWithDriver,
                          icon: baseIcon(
                            Iconsax.message_copy,
                            size: 18,
                            color: cs.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Color _rideStatusColor(String status, ColorScheme cs) {
    switch (status.toLowerCase()) {
      case 'upcoming':
        return AppColors.success;
      case 'completed':
        return cs.primary;
      case 'cancelled':
      case 'canceled':
        return cs.error;
      default:
        return cs.onSurfaceVariant;
    }
  }

  Future<void> _confirmCancelBooking(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Cancel booking?'),
        content: const Text(
          'Are you sure you want to cancel this seat reservation?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogCtx).colorScheme.error,
            ),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.cancelBooking();
    }
  }

  Future<void> _openRatingDialog(
    BuildContext context,
    Color accentColor,
  ) async {
    int selectedRating = 5;
    final commentCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Rate your ride'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return IconButton(
                    onPressed: () => setState(() => selectedRating = star),
                    icon: Icon(
                      star <= selectedRating ? Icons.star : Icons.star_border,
                      color: accentColor,
                      size: 30,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: commentCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Optional feedback for your driver',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final ok = await controller.rateBooking(
                  rating: selectedRating,
                  comment: commentCtrl.text,
                );
                if (ok && dialogCtx.mounted) {
                  Navigator.of(dialogCtx).pop();
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(96, 40),
              ),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
    commentCtrl.dispose();
  }
}

class _BookingSummaryCard extends StatelessWidget {
  const _BookingSummaryCard({
    required this.booking,
    required this.accentColor,
    required this.onCopyCode,
    this.onCancelTap,
    this.onRateTap,
  });

  final TripsModel booking;
  final Color accentColor;
  final VoidCallback onCopyCode;
  final VoidCallback? onCancelTap;
  final VoidCallback? onRateTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final badgeColor = booking.isConfirmed
        ? AppColors.success
        : (booking.isPending ? AppColors.warning : cs.error);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      booking.isConfirmed
                          ? Iconsax.tick_circle
                          : (booking.isPending
                                ? Iconsax.clock_copy
                                : Iconsax.close_circle_copy),
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      booking.statusLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onCopyCode,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        booking.codeLabel,
                        style: GoogleFonts.sourceCodePro(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Iconsax.copy_copy,
                        size: 14,
                        color: cs.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: cs.outlineVariant, height: 1),
          const SizedBox(height: 12),
          _SummaryRow(
            label: 'Pickup',
            value: booking.pickup.name.isNotEmpty
                ? booking.pickup.name
                : booking.fromCity,
          ),
          const SizedBox(height: 6),
          _SummaryRow(
            label: 'Drop',
            value: booking.drop.name.isNotEmpty
                ? booking.drop.name
                : booking.toCity,
          ),
          const SizedBox(height: 6),
          _SummaryRow(label: 'Seats booked', value: booking.seatsLabel),
          const SizedBox(height: 6),
          _SummaryRow(
            label: 'Fare',
            value: '${booking.seatsBooked} × ₹${booking.pricePerSeat} = ${booking.fareLabel}',
            highlightColor: accentColor,
          ),
          if (booking.passengerNote != null &&
              booking.passengerNote!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Your note: ${booking.passengerNote!}',
              style: textTheme.bodySmall,
            ),
          ],
          if (booking.driverNote != null &&
              booking.driverNote!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Driver note: ${booking.driverNote!}',
              style: textTheme.bodySmall,
            ),
          ],
          if (booking.cancellationReason != null &&
              booking.cancellationReason!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Cancellation reason: ${booking.cancellationReason!}',
              style: textTheme.bodySmall?.copyWith(color: cs.error),
            ),
          ],
          if (onCancelTap != null || onRateTap != null) ...[
            const SizedBox(height: 12),
            Divider(color: cs.outlineVariant, height: 1),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onRateTap != null)
                  TextButton.icon(
                    onPressed: onRateTap,
                    style: TextButton.styleFrom(foregroundColor: accentColor),
                    icon: const Icon(Iconsax.star_1, size: 16),
                    label: const Text('Rate ride'),
                  ),
                if (onCancelTap != null)
                  TextButton.icon(
                    onPressed: onCancelTap,
                    style: TextButton.styleFrom(foregroundColor: cs.error),
                    icon: const Icon(Iconsax.close_circle_copy, size: 16),
                    label: const Text('Cancel booking'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlightColor,
  });

  final String label;
  final String value;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(label, style: textTheme.bodySmall),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: textTheme.labelMedium?.copyWith(
              color: highlightColor ?? Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _RouteTimelineCard extends StatelessWidget {
  const _RouteTimelineCard({required this.stops, required this.ride});

  final List<RideStopoverModel> stops;
  final RidesModel ride;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Route & stopovers', style: textTheme.titleMedium),
              if (ride.durationLabel.isNotEmpty)
                Text(ride.durationLabel, style: textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(stops.length, (i) {
            final stop = stops[i];
            final isLast = i == stops.length - 1;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 66,
                    child: Text(
                      stop.timeLabel,
                      style: stop.isEndpoint
                          ? textTheme.labelLarge
                          : textTheme.bodySmall,
                    ),
                  ),
                  Column(
                    children: [
                      const SizedBox(height: 4),
                      Container(
                        width: stop.isEndpoint ? 12 : 10,
                        height: stop.isEndpoint ? 12 : 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isLast
                              ? cs.primary
                              : (stop.isEndpoint
                                    ? cs.surfaceContainerLowest
                                    : cs.secondary),
                          border: stop.isEndpoint && !isLast
                              ? Border.all(color: cs.primary, width: 2)
                              : null,
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: cs.primary,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stop.city.isNotEmpty ? stop.city : stop.name,
                                  style: stop.isEndpoint
                                      ? textTheme.labelLarge
                                      : textTheme.labelMedium,
                                ),
                                if (stop.name.isNotEmpty)
                                  Text(stop.name, style: textTheme.bodySmall),
                              ],
                            ),
                          ),
                          if (!stop.isEndpoint && stop.priceFromOrigin > 0)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: cs.outlineVariant),
                              ),
                              child: Text(
                                '₹${stop.priceFromOrigin}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: cs.onSurfaceVariant,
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
          }),
        ],
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({
    required this.driver,
    required this.accentColor,
    required this.onChatTap,
  });

  final RideDriverModel driver;
  final Color accentColor;
  final VoidCallback onChatTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final neverCancels = driver.reliability?.neverCancels ?? false;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundImage: driver.hasNetworkAvatar
                        ? NetworkImage(driver.resolvedAvatarUrl!)
                        : null,
                    backgroundColor: cs.secondaryContainer,
                    child: driver.hasNetworkAvatar
                        ? null
                        : Text(
                            driver.initials,
                            style: textTheme.titleMedium?.copyWith(
                              color: cs.onSecondaryContainer,
                            ),
                          ),
                  ),
                  if (driver.isApprovedDriver)
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: cs.surfaceContainerLowest,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(driver.displayName, style: textTheme.titleMedium),
                    Row(
                      children: [
                        Icon(Iconsax.star_1, size: 15, color: accentColor),
                        const SizedBox(width: 4),
                        Text(driver.ratingLabel, style: textTheme.labelMedium),
                        Text(
                          ' • ${driver.reviewsLabel}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if (driver.memberSince.isNotEmpty)
                      Text(
                        'Member since ${driver.memberSince}',
                        style: textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: onChatTap,
                icon: Icon(Iconsax.message_copy, size: 16, color: cs.onSurface),
                label: const Text('Chat'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  backgroundColor: cs.surfaceContainerLow,
                  foregroundColor: cs.onSurface,
                ),
              ),
            ],
          ),
          if (driver.displayBio.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              driver.displayBio,
              style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
          if (driver.isApprovedDriver || neverCancels) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (driver.isApprovedDriver)
                  const _MetaPill(
                    icon: Iconsax.shield_tick,
                    label: 'Verified driver',
                    color: AppColors.success,
                  ),
                if (neverCancels)
                  const _MetaPill(
                    icon: Iconsax.calendar_tick_copy,
                    label: 'Never cancels',
                    color: AppColors.success,
                  ),
              ],
            ),
          ],
          if (driver.travelPreferences.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: driver.travelPreferences
                  .map(
                    (pref) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        pref,
                        style: textTheme.labelSmall?.copyWith(
                          color: cs.onSecondaryContainer,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.accentColor});

  final RideVehicleModel vehicle;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: cs.secondaryContainer.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
                child: Icon(Iconsax.car_copy, color: accentColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.displayWithColor.isNotEmpty
                          ? vehicle.displayWithColor
                          : 'Vehicle details',
                      style: textTheme.titleMedium,
                    ),
                    Row(
                      children: [
                        if (vehicle.registrationNumber.isNotEmpty) ...[
                          Text(
                            vehicle.registrationNumber,
                            style: GoogleFonts.sourceCodePro(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          Text(' • ', style: textTheme.bodySmall),
                        ],
                        Text(
                          '${vehicle.typeLabel} • ${vehicle.seatsLabel}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (vehicle.isApproved)
                const Icon(
                  Iconsax.tick_circle,
                  size: 18,
                  color: AppColors.success,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetaPill(
                icon: Iconsax.wind_copy,
                label: vehicle.acAvailable ? 'AC available' : 'Non-AC',
                color: vehicle.acAvailable
                    ? AppColors.success
                    : cs.onSurfaceVariant,
              ),
              _MetaPill(
                icon: Iconsax.briefcase_copy,
                label: vehicle.luggageAllowed
                    ? 'Luggage allowed'
                    : 'No large luggage',
                color: vehicle.luggageAllowed
                    ? AppColors.success
                    : cs.onSurfaceVariant,
              ),
              _MetaPill(
                icon: Iconsax.forbidden_2_copy,
                label: vehicle.smokingAllowed
                    ? 'Smoking allowed'
                    : 'No smoking',
                color: vehicle.smokingAllowed
                    ? AppColors.warning
                    : cs.onSurfaceVariant,
              ),
              _MetaPill(
                icon: Iconsax.pet_copy,
                label: vehicle.petsAllowed ? 'Pets welcome' : 'No pets',
                color: vehicle.petsAllowed
                    ? AppColors.success
                    : cs.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InstructionsCard extends StatelessWidget {
  const _InstructionsCard({
    required this.instructions,
    required this.accentColor,
  });

  final String instructions;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Iconsax.note_2_copy, size: 18, color: accentColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Driver instructions', style: textTheme.labelMedium),
                const SizedBox(height: 2),
                Text(
                  instructions,
                  style: textTheme.bodySmall?.copyWith(color: cs.onSurface),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverReviewsCard extends StatelessWidget {
  const _DriverReviewsCard({
    required this.reviews,
    required this.accentColor,
  });

  final List<RideReviewModel> reviews;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Driver reviews (${reviews.length})',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          if (reviews.isEmpty)
            Text(
              'No reviews yet for this driver.',
              style: textTheme.bodySmall,
            )
          else
            ...List.generate(reviews.length, (i) {
              final r = reviews[i];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (i > 0) ...[
                    const SizedBox(height: 10),
                    Divider(color: cs.outlineVariant, height: 1),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: cs.secondaryContainer,
                        child: Text(
                          r.initials,
                          style: textTheme.labelSmall?.copyWith(
                            color: cs.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.displayName, style: textTheme.labelMedium),
                            if (r.dateLabel.isNotEmpty)
                              Text(r.dateLabel, style: textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Icon(Iconsax.star_1, size: 14, color: accentColor),
                      const SizedBox(width: 3),
                      Text(r.ratingLabel, style: textTheme.labelMedium),
                    ],
                  ),
                  if (r.comment.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(r.comment, style: textTheme.bodySmall),
                  ],
                ],
              );
            }),
        ],
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.icon,
    required this.color,
    required this.background,
    required this.foreground,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final Color foreground;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.labelLarge?.copyWith(color: foreground),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: textTheme.bodySmall?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: cs.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
