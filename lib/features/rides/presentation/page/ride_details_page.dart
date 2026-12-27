import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/rides/presentation/controller/ride_details_controller.dart';
import 'package:rides_sharing/features/rides/presentation/widgets/route_map_webview.dart';

/// Ride Details & Booking page built on centralized [BaseWidget] and
/// [RideDetailsController], with an interactive OpenStreetMap/Leaflet route preview.
class RideDetailsPage extends BaseWidget<RideDetailsController> {
  const RideDetailsPage({super.key});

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
          return baseLoadingState(message: 'Loading ride details...');
        }
        return baseEmptyState(
          title: 'Ride unavailable',
          subtitle: controller.errorMessage.value.isNotEmpty
              ? controller.errorMessage.value
              : 'Could not load this ride.',
          icon: Iconsax.car_copy,
          actionTitle: 'Go back',
          onAction: () => Get.back(),
        );
      }

      final stops = ride.timelineStops;
      final driver = ride.driver;
      final vehicle = ride.vehicle;
      final seatsToBook = controller.seatsToBook.value;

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
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                RouteMapWebView(
                  stops: stops,
                  height: 210,
                  routeLabel: ride.viaLabel,
                  onOpenExternalMap: controller.openInGoogleMaps,
                ),
                const SizedBox(height: 16),

                // Route & stopovers timeline card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Route & stopovers', style: textTheme.titleMedium),
                      const SizedBox(height: 12),
                      ...List.generate(stops.length, (i) {
                        final stop = stops[i];
                        final isLast = i == stops.length - 1;
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 64,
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
                                          ? Border.all(
                                              color: cs.primary,
                                              width: 2,
                                            )
                                          : null,
                                    ),
                                  ),
                                  if (!isLast)
                                    Expanded(
                                      child: Container(
                                        width: 2,
                                        color: cs.primary,
                                        margin: const EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    bottom: isLast ? 0 : 18,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        stop.city,
                                        style: stop.isEndpoint
                                            ? textTheme.labelLarge
                                            : textTheme.labelMedium,
                                      ),
                                      if (stop.name.isNotEmpty)
                                        Text(
                                          stop.name,
                                          style: textTheme.bodySmall,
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
                ),
                const SizedBox(height: 16),

                // Driver & Vehicle Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Column(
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
                                Text(
                                  driver.displayName,
                                  style: textTheme.titleMedium,
                                ),
                                Row(
                                  children: [
                                    baseIcon(
                                      Iconsax.star_1,
                                      size: 16,
                                      color: accentColor,
                                    )!,
                                    const SizedBox(width: 4),
                                    Text(
                                      driver.ratingLabel,
                                      style: textTheme.labelMedium,
                                    ),
                                    Text(
                                      ' • ${driver.reviewsLabel}',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 40,
                            child: OutlinedButton.icon(
                              onPressed: controller.openChatWithDriver,
                              icon: baseIcon(
                                Iconsax.message_copy,
                                size: 16,
                                color: cs.onSurface,
                              )!,
                              label: const Text('Chat'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                backgroundColor: cs.surfaceContainerLow,
                                foregroundColor: cs.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (driver.displayBio.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            driver.displayBio,
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Divider(color: cs.outlineVariant, height: 1),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                baseIcon(
                                  Iconsax.car_copy,
                                  color: accentColor,
                                  size: 20,
                                )!,
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        vehicle.displayWithColor,
                                        style: textTheme.labelMedium,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (vehicle.registrationNumber.isNotEmpty)
                                        Text(
                                          vehicle.registrationNumber,
                                          style: GoogleFonts.sourceCodePro(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                baseIcon(
                                  Iconsax.shield_tick,
                                  color: AppColors.success,
                                  size: 20,
                                )!,
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        driver.verificationLabel,
                                        style: textTheme.labelMedium,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        ride.badgeLabel,
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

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
                          child: Text(
                            ride.instructions,
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // Seat selection card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Seats to book', style: textTheme.titleMedium),
                          Text(
                            ride.seatsShortLabel,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _CircleStepBtn(
                            icon: Iconsax.minus_copy,
                            onTap: controller.decrementSeats,
                          ),
                          SizedBox(
                            width: 34,
                            child: Text(
                              '$seatsToBook',
                              textAlign: TextAlign.center,
                              style: textTheme.titleMedium,
                            ),
                          ),
                          _CircleStepBtn(
                            icon: Iconsax.add_copy,
                            onTap: controller.incrementSeats,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sticky bottom booking CTA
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
                    Text('Total fare', style: textTheme.bodySmall),
                    Text(
                      '₹${controller.totalFare}',
                      style: textTheme.headlineMedium,
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: baseButton(
                    'Request $seatsToBook ${seatsToBook == 1 ? 'seat' : 'seats'}',
                    isLoading: controller.isBooking.value,
                    onTap: controller.requestBooking,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _CircleStepBtn extends StatelessWidget {
  const _CircleStepBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLow,
      shape: CircleBorder(side: BorderSide(color: cs.outlineVariant)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 18, color: cs.onSurface),
        ),
      ),
    );
  }
}
