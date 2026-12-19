import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/rides/data/model/safar_ride_data.dart';

/// SafarShare Screen 3: Available Rides Listing (from Stitch AvailableRides.html).
class AvailableRidesPage extends StatefulWidget {
  const AvailableRidesPage({super.key});

  @override
  State<AvailableRidesPage> createState() => _AvailableRidesPageState();
}

class _AvailableRidesPageState extends State<AvailableRidesPage> {
  String _sort = 'earliest'; // 'earliest' | 'price'
  bool _multiSeatOnly = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final fromCity = (args['from'] as String?) ?? 'Lucknow';
    final toCity = (args['to'] as String?) ?? 'New Delhi';
    final date = (args['date'] as String?) ?? 'Today, 19 Dec';
    final seats = (args['seats'] as int?) ?? 1;

    final rides = SafarShareData.availableRides
        .where((r) => !_multiSeatOnly || r.seatsLeft >= 2)
        .toList();

    rides.sort((a, b) {
      if (_sort == 'price') {
        return a.priceInr.compareTo(b.priceInr);
      }
      return a.departureSortKey.compareTo(b.departureSortKey);
    });

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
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
              border: Border(
                bottom: BorderSide(color: cs.outlineVariant),
              ),
            ),
            child: Column(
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
                                      '$fromCity → $toCity',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelLarge,
                                    ),
                                    Text(
                                      '$date • $seats ${seats == 1 ? 'seat' : 'seats'}',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Iconsax.edit_2_copy,
                                size: 18,
                                color: cs.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: cs.surfaceContainerLow,
                      shape: CircleBorder(
                        side: BorderSide(color: cs.outlineVariant),
                      ),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          setState(() {
                            _multiSeatOnly = !_multiSeatOnly;
                          });
                        },
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Iconsax.setting_4_copy,
                            color: cs.primary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Sort & Filter Chips
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'Earliest',
                          selected: _sort == 'earliest',
                          onTap: () => setState(() => _sort = 'earliest'),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Lowest price',
                          selected: _sort == 'price',
                          onTap: () => setState(() => _sort = 'price'),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: '2+ seats',
                          selected: _multiSeatOnly,
                          isSecondaryAccent: true,
                          onTap: () => setState(
                            () => _multiSeatOnly = !_multiSeatOnly,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Count banner & Rides list
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${rides.length} rides available',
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
                      onTap: () {
                        Get.toNamed(AppRoutes.rideDetails, arguments: ride);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
    final cs = Theme.of(context).colorScheme;
    final bg = selected
        ? (isSecondaryAccent ? cs.secondaryContainer : cs.primary)
        : cs.surfaceContainerLow;
    final fg = selected
        ? (isSecondaryAccent ? cs.primary : cs.onPrimary)
        : cs.onSurface;
    final border = selected
        ? (isSecondaryAccent ? cs.primary : cs.primary)
        : cs.outlineVariant;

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

  final SafarRide ride;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final seatsColor = ride.seatsLeft == 1
        ? cs.error
        : (ride.seatsLeft >= 3 ? AppColors.success : cs.tertiary);

    IconData badgeIconData = Iconsax.flash_1;
    Color badgeColor = cs.primary;
    if (ride.badgeIcon == 'ac') {
      badgeIconData = Iconsax.wind_2_copy;
      badgeColor = cs.onSurfaceVariant;
    } else if (ride.badgeIcon == 'back') {
      badgeIconData = Iconsax.people_copy;
      badgeColor = cs.onSurfaceVariant;
    }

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
                        // Departure
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 48,
                              child: Text(
                                ride.departureTime,
                                style: textTheme.titleMedium,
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
                                    ride.fromCity,
                                    style: textTheme.labelLarge,
                                  ),
                                  Text(
                                    ride.fromLandmark,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // Duration line
                        Row(
                          children: [
                            SizedBox(
                              width: 48,
                              child: Text(
                                ride.duration,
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
                            if (!ride.isDirect)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: cs.secondaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  ride.viaLabel,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: cs.onSecondaryContainer,
                                    fontSize: 11,
                                  ),
                                ),
                              )
                            else
                              Text(
                                ride.viaLabel,
                                style: textTheme.bodySmall,
                              ),
                          ],
                        ),
                        // Arrival
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 48,
                              child: Text(
                                ride.arrivalTime,
                                style: textTheme.titleMedium,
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
                                    ride.toCity,
                                    style: textTheme.labelLarge,
                                  ),
                                  Text(
                                    ride.toLandmark,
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
                  // Price & seats left
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${ride.priceInr}',
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${ride.seatsLeft} ${ride.seatsLeft == 1 ? 'seat' : 'seats'} left',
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
                        backgroundImage: AssetImage(ride.driverAvatar),
                        backgroundColor: cs.surfaceContainer,
                      ),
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
                                ride.driverName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelLarge,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(Iconsax.star_1, size: 14, color: cs.tertiary),
                            const SizedBox(width: 2),
                            Text(
                              '${ride.driverRating}',
                              style: textTheme.labelSmall?.copyWith(
                                color: cs.tertiary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${ride.vehicleModel} • ${ride.vehicleColor}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(badgeIconData, size: 16, color: badgeColor),
                      const SizedBox(width: 4),
                      Text(
                        ride.badgeLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: badgeColor,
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
