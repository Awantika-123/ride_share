import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/components/app_buttons.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';
import 'package:rides_sharing/features/rides/presentation/controller/publish_ride_detail_controller.dart';
import 'package:rides_sharing/features/rides/presentation/widgets/route_map_webview.dart';

/// Published Ride Detail page powered by `GET /rides/{id}` and list metadata
/// (`pending_requests_count`, `confirmed_bookings_count`) via
/// [PublishRideDetailController] and [PublishRideDetailBinding].
class PublishRideDetailPage extends BaseWidget<PublishRideDetailController> {
  const PublishRideDetailPage({super.key});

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

      if (ride == null) {
        if (controller.isRefreshing.value) {
          return baseLoadingState(message: 'Loading published ride...');
        }
        return baseEmptyState(
          title: 'Ride unavailable',
          subtitle: controller.errorMessage.value.isNotEmpty
              ? controller.errorMessage.value
              : 'Could not load this published ride.',
          icon: Iconsax.car_copy,
          actionTitle: 'Retry',
          onAction: controller.refreshDetails,
        );
      }

      final stops = ride.timelineStops;
      final vehicle = ride.vehicle;
      final driver = ride.driver;

      return Column(
        children: [
          // Header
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
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.errorContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Iconsax.warning_2_copy,
                            size: 20,
                            color: cs.error,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ride cancelled',
                                  style: textTheme.labelLarge?.copyWith(
                                    color: cs.onErrorContainer,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ride.cancellationReason!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: cs.onErrorContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Summary Stats Card
                  _PublishedStatsCard(ride: ride, accentColor: accentColor),
                  const SizedBox(height: 16),

                  // Booking Requests Section
                  _BookingRequestsSection(
                    requests: ride.bookingRequests,
                    pendingCount: ride.pendingRequestsCount,
                    processingRequestId: controller.processingRequestId.value,
                    onAccept: controller.acceptRequest,
                    onDecline: controller.declineRequest,
                  ),
                  const SizedBox(height: 16),

                  // Interactive Route Map
                  RouteMapWebView(
                    stops: stops,
                    routePoints: ride.routePoints,
                    height: 205,
                    routeLabel: ride.viaLabel,
                    onOpenExternalMap: controller.openInGoogleMaps,
                  ),
                  const SizedBox(height: 16),

                  // Route & Stopovers Timeline
                  _RouteTimelineCard(stops: stops, ride: ride),
                  const SizedBox(height: 16),

                  // Vehicle & Amenities Card
                  _VehicleCard(vehicle: vehicle, accentColor: accentColor),

                  if (ride.instructions.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Iconsax.note_2_copy,
                            size: 18,
                            color: accentColor,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ride instructions',
                                  style: textTheme.labelMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ride.instructions,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: cs.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  _DriverPreviewCard(driver: driver, accentColor: accentColor),
                  if (ride.status.toLowerCase() == 'upcoming') ...[
                    const SizedBox(height: 16),
                    AppButton(
                      title: 'Cancel published ride',
                      isOutlined: true,
                      isLoading: controller.isCancelling.value,
                      foregroundColor: cs.error,
                      onTap: () => _confirmCancelRide(context),
                      icon: Icon(
                        Iconsax.close_circle_copy,
                        size: 18,
                        color: cs.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          // Sticky Bottom Bar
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
                    Text('Price per seat', style: textTheme.bodySmall),
                    Text(ride.priceLabel, style: textTheme.headlineMedium),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          title: 'Directions',
                          isOutlined: true,
                          onTap: controller.openInGoogleMaps,
                          icon: Icon(
                            Iconsax.routing_copy,
                            size: 18,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          title: 'Share',
                          onTap: controller.shareRide,
                          icon: Icon(
                            Iconsax.export_3_copy,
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

  Future<void> _confirmCancelRide(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Cancel published ride?'),
        content: const Text(
          'This will cancel the ride and notify passengers with bookings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Keep ride'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogCtx).colorScheme.error,
            ),
            child: const Text('Cancel ride'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.cancelPublishedRide();
    }
  }
}

class _PublishedStatsCard extends StatelessWidget {
  const _PublishedStatsCard({required this.ride, required this.accentColor});

  final RidesModel ride;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final statusColor = ride.status.toLowerCase() == 'upcoming'
        ? AppColors.success
        : (ride.status.toLowerCase() == 'cancelled' ||
                  ride.status.toLowerCase() == 'canceled'
              ? cs.error
              : accentColor);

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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (ride.statusLabel.isNotEmpty)
                _Pill(
                  icon: Iconsax.status_copy,
                  label: ride.statusLabel,
                  color: statusColor,
                ),
              _Pill(
                icon: ride.instantBooking
                    ? Iconsax.flash_1_copy
                    : Iconsax.shield_tick,
                label: ride.instantBookingLabel,
                color: accentColor,
              ),
              _Pill(
                icon: Iconsax.people_copy,
                label: ride.seatsLabel,
                color: cs.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Pending',
                  value: '${ride.pendingRequestsCount}',
                  valueColor: ride.hasPendingRequests
                      ? AppColors.warning
                      : cs.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: 'Confirmed',
                  value: '${ride.confirmedBookingsCount}',
                  valueColor: ride.confirmedBookingsCount > 0
                      ? AppColors.success
                      : cs.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: 'Seats',
                  value: '${ride.bookedSeatsCount}/${ride.totalSeats}',
                  valueColor: cs.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: cs.outlineVariant, height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Estimated earnings', style: textTheme.bodySmall),
              Text(
                ride.estimatedEarningsLabel,
                style: textTheme.titleMedium?.copyWith(color: accentColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        children: [
          Text(value, style: textTheme.titleLarge?.copyWith(color: valueColor)),
          const SizedBox(height: 2),
          Text(label, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _BookingRequestsSection extends StatelessWidget {
  const _BookingRequestsSection({
    required this.requests,
    required this.pendingCount,
    required this.processingRequestId,
    required this.onAccept,
    required this.onDecline,
  });

  final List<RideBookingRequestModel> requests;
  final int pendingCount;
  final String processingRequestId;
  final ValueChanged<RideBookingRequestModel> onAccept;
  final ValueChanged<RideBookingRequestModel> onDecline;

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
              Expanded(
                child: Text('Booking requests', style: textTheme.titleMedium),
              ),
              if (pendingCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$pendingCount pending',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (requests.isEmpty)
            Text(
              'No booking requests yet for this ride.',
              style: textTheme.bodySmall,
            )
          else
            ...List.generate(requests.length, (i) {
              final req = requests[i];
              final isBusy = processingRequestId == req.id;
              return Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              req.passengerName,
                              style: textTheme.labelLarge,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            req.requestSummary,
                            style: textTheme.labelSmall?.copyWith(
                              color: req.isPending
                                  ? AppColors.warning
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (req.isPending)
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                title: 'Accept',
                                isLoading: isBusy,
                                onTap: () => onAccept(req),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: AppButton(
                                title: 'Decline',
                                isOutlined: true,
                                onTap: isBusy ? null : () => onDecline(req),
                              ),
                            ),
                          ],
                        )
                      else
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 7),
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
              _Pill(
                icon: Iconsax.wind_copy,
                label: vehicle.acAvailable ? 'AC available' : 'Non-AC',
                color: vehicle.acAvailable
                    ? AppColors.success
                    : cs.onSurfaceVariant,
              ),
              _Pill(
                icon: Iconsax.briefcase_copy,
                label: vehicle.luggageAllowed
                    ? 'Luggage allowed'
                    : 'No large luggage',
                color: vehicle.luggageAllowed
                    ? AppColors.success
                    : cs.onSurfaceVariant,
              ),
              _Pill(
                icon: Iconsax.forbidden_2_copy,
                label: vehicle.smokingAllowed
                    ? 'Smoking allowed'
                    : 'No smoking',
                color: vehicle.smokingAllowed
                    ? AppColors.warning
                    : cs.onSurfaceVariant,
              ),
              _Pill(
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

class _DriverPreviewCard extends StatelessWidget {
  const _DriverPreviewCard({required this.driver, required this.accentColor});

  final RideDriverModel driver;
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
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 24,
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
                        width: 18,
                        height: 18,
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
                          size: 11,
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
                        Icon(Iconsax.star_1, size: 14, color: accentColor),
                        const SizedBox(width: 4),
                        Text(driver.ratingLabel, style: textTheme.labelMedium),
                        Text(
                          ' • ${driver.reviewsLabel}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (driver.isApprovedDriver)
                const _Pill(
                  icon: Iconsax.shield_tick,
                  label: 'Verified',
                  color: AppColors.success,
                ),
            ],
          ),
          if (driver.displayBio.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              driver.displayBio,
              style: textTheme.bodySmall?.copyWith(color: cs.onSurface),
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

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: cs.onSurface, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
