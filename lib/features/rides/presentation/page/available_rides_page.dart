import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';
import 'package:rides_sharing/features/rides/presentation/controller/available_rides_controller.dart';
import 'package:rides_sharing/features/rides/presentation/widgets/rides_loading_skeleton.dart';

/// Available Rides listing powered by `GET /rides/search` via [AvailableRidesController].
class AvailableRidesPage extends BaseWidget<AvailableRidesController> {
  const AvailableRidesPage({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    final isLight = theme.brightness == Brightness.light;
    final accentColor = isLight ? cs.tertiary : cs.primary;

    return Column(
      children: [
        // Sticky Contextual Header
        Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 8,
            left: 8,
            right: 16,
            bottom: 10,
          ),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            border: Border(bottom: BorderSide(color: cs.outlineVariant)),
          ),
          child: Obx(() {
            final sort = controller.sortBy;
            final multiSeatOnly = controller.multiSeatOnly;
            final activeCount = controller.activeFilterCount;
            final seats = controller.seats.value;

            return Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Iconsax.arrow_left_2_copy, size: 22),
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => Get.back(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: cs.outlineVariant),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${controller.fromCity.value} → ${controller.toCity.value}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelLarge,
                                    ),
                                    Text(
                                      '${controller.dateLabel.value} • $seats ${seats == 1 ? 'seat' : 'seats'}',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Iconsax.edit_2_copy,
                                size: 18,
                                color: accentColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Material(
                          color: activeCount > 0
                              ? cs.secondaryContainer
                              : cs.surfaceContainerLow,
                          shape: CircleBorder(
                            side: BorderSide(
                              color: activeCount > 0
                                  ? cs.primary
                                  : cs.outlineVariant,
                            ),
                          ),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => controller.openFilterSheet(context),
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Iconsax.setting_4_copy,
                                color: accentColor,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        if (activeCount > 0)
                          Positioned(
                            right: -2,
                            top: -2,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 18,
                                minHeight: 18,
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: cs.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: cs.surfaceContainerLowest,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                '$activeCount',
                                style: textTheme.labelSmall?.copyWith(
                                  color: cs.onPrimary,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'Earliest',
                          selected: sort == 'earliest',
                          onTap: () => controller.setSort('earliest'),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Lowest price',
                          selected: sort == 'price_low',
                          onTap: () => controller.setSort('price_low'),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Top rated',
                          selected: sort == 'rating_high',
                          onTap: () => controller.setSort('rating_high'),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: '2+ seats',
                          selected: multiSeatOnly,
                          isSecondaryAccent: true,
                          onTap: controller.toggleMultiSeatOnly,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ),

        // Body: Loading Skeleton / Error / Empty / Rides List
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const RidesLoadingSkeleton();
            }

            if (controller.errorMessage.value.isNotEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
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
                          'Could not load rides',
                          style: textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          controller.errorMessage.value,
                          style: textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 18),
                        baseButton(
                          'Retry',
                          onTap: controller.fetchRides,
                          icon: const Icon(Iconsax.refresh_copy, size: 18),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final rides = controller.filteredRides;
            if (rides.isEmpty) {
              final hasFilters = controller.activeFilterCount > 0;
              return baseEmptyState(
                title: 'No rides found',
                subtitle: hasFilters
                    ? 'No rides match your active filters. Try resetting them.'
                    : 'No rides available for ${controller.fromCity.value} → ${controller.toCity.value} right now.',
                icon: Iconsax.car_copy,
                actionTitle: hasFilters ? 'Reset filters' : 'Change route',
                onAction:
                    hasFilters ? controller.resetFilters : () => Get.back(),
              );
            }

            return RefreshIndicator(
              color: accentColor,
              onRefresh: controller.fetchRides,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${rides.length} ${rides.length == 1 ? 'ride' : 'rides'} available',
                        style: textTheme.titleMedium,
                      ),
                      Text(
                        'Includes stopover matches',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...rides.map(
                    (ride) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _RideCard(
                        ride: ride,
                        onTap: () => Get.toNamed(
                          AppRoutes.rideDetails,
                          arguments: ride,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.isSecondaryAccent = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool isSecondaryAccent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final secondaryFg = isLight ? cs.tertiary : cs.primary;

    final bg = selected
        ? (isSecondaryAccent ? cs.secondaryContainer : cs.primary)
        : cs.surfaceContainerLow;
    final fg = selected
        ? (isSecondaryAccent ? secondaryFg : cs.onPrimary)
        : cs.onSurface;
    final border = selected ? cs.primary : cs.outlineVariant;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

class _RideCard extends StatelessWidget {
  const _RideCard({required this.ride, required this.onTap});

  final RidesModel ride;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final accentColor = isLight ? cs.tertiary : cs.primary;
    final driver = ride.driver;
    final vehicle = ride.vehicle;

    final seatsColor = ride.availableSeats <= 1
        ? cs.error
        : (ride.availableSeats >= 3 ? AppColors.success : cs.tertiary);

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
            children: [
              // Timeline + Price
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 64,
                              child: Text(
                                ride.departureTimeLabel,
                                maxLines: 1,
                                style: textTheme.labelLarge,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerLowest,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: cs.primary,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ride.origin.city,
                                    style: textTheme.labelLarge,
                                  ),
                                  Text(
                                    ride.origin.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            SizedBox(
                              width: 64,
                              child: Text(
                                ride.durationLabel,
                                style: textTheme.bodySmall,
                              ),
                            ),
                            SizedBox(
                              width: 10,
                              child: Center(
                                child: Container(
                                  width: 2,
                                  height: 24,
                                  color: cs.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: ride.isDirect
                                      ? Colors.transparent
                                      : cs.secondaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  ride.viaLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: ride.isDirect
                                      ? textTheme.bodySmall
                                      : textTheme.labelSmall?.copyWith(
                                          color: cs.onSecondaryContainer,
                                          fontSize: 11,
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 64,
                              child: Text(
                                ride.arrivalTimeLabel,
                                maxLines: 1,
                                style: textTheme.labelLarge,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: cs.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ride.destination.city,
                                    style: textTheme.labelLarge,
                                  ),
                                  Text(
                                    ride.destination.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(ride.priceLabel, style: textTheme.headlineMedium),
                      const SizedBox(height: 2),
                      Text(
                        ride.seatsLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: seatsColor,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: cs.outlineVariant, height: 1),
              const SizedBox(height: 12),

              // Driver row
              Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundImage: driver.hasNetworkAvatar
                            ? NetworkImage(driver.resolvedAvatarUrl!)
                            : null,
                        backgroundColor: cs.secondaryContainer,
                        child: driver.hasNetworkAvatar
                            ? null
                            : Text(
                                driver.initials,
                                style: textTheme.labelLarge?.copyWith(
                                  color: cs.onSecondaryContainer,
                                ),
                              ),
                      ),
                      if (driver.isApprovedDriver)
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: cs.surfaceContainerLowest,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 10,
                              color: Colors.white,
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
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                driver.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelLarge,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(Iconsax.star_1, size: 14, color: accentColor),
                            const SizedBox(width: 2),
                            Text(
                              driver.ratingLabel,
                              style: textTheme.labelSmall?.copyWith(
                                color: accentColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          vehicle.displayWithColor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        ride.isPartialMatch
                            ? Iconsax.routing_copy
                            : Iconsax.flash_1,
                        size: 15,
                        color: accentColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        ride.badgeLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: accentColor,
                        ),
                      ),
                    ],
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
