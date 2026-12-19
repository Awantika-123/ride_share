import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/core/utils/app_assets.dart';
import 'package:rides_sharing/features/main/presentation/controller/main_controller.dart';
import 'package:rides_sharing/features/rides/data/model/safar_ride_data.dart';

/// SafarShare Screen 4: Ride Details & Booking (from Stitch RideDetails.html).
class RideDetailsPage extends StatefulWidget {
  const RideDetailsPage({super.key});

  @override
  State<RideDetailsPage> createState() => _RideDetailsPageState();
}

class _RideDetailsPageState extends State<RideDetailsPage> {
  int _seatsToBook = 1;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final ride = (Get.arguments is SafarRide)
        ? Get.arguments as SafarRide
        : SafarShareData.availableRides.first;

    final totalFare = _seatsToBook * ride.priceInr;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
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
                  icon: const Icon(Iconsax.arrow_left_2_copy, size: 22),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Today, 19 Dec', style: textTheme.titleMedium),
                      Text(
                        '${ride.distanceKm} km • ${ride.duration}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ride link copied')),
                    );
                  },
                  icon: Icon(
                    Iconsax.export_3_copy,
                    size: 20,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // Scrollable content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Route Map Preview
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: cs.outlineVariant),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Stack(
                      children: [
                        SizedBox(
                          height: 150,
                          width: double.infinity,
                          child: Image.asset(
                            AppAssets.routeMap,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: cs.secondaryContainer,
                              alignment: Alignment.center,
                              child: Icon(
                                Iconsax.map_1_copy,
                                size: 40,
                                color: cs.primary,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 10,
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: cs.outlineVariant),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Text(
                              'Agra–Lucknow Expy',
                              style: textTheme.labelSmall?.copyWith(
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                      ...List.generate(ride.stopovers.length, (i) {
                        final stop = ride.stopovers[i];
                        final isLast = i == ride.stopovers.length - 1;
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 48,
                                child: Text(
                                  stop.time,
                                  style: stop.isEndpoint
                                      ? textTheme.labelLarge?.copyWith(
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        )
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
                                      Text(
                                        stop.landmark,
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

                // Driver Info Card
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
                                backgroundImage: AssetImage(ride.driverAvatar),
                              ),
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
                                  ride.driverName,
                                  style: textTheme.titleMedium,
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      Iconsax.star_1,
                                      size: 16,
                                      color: cs.tertiary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${ride.driverRating}',
                                      style: textTheme.labelMedium,
                                    ),
                                    Text(
                                      ' • ${ride.driverReviews} reviews',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              if (Get.isRegistered<MainController>()) {
                                Get.until(
                                  (route) =>
                                      route.settings.name == AppRoutes.main ||
                                      route.isFirst,
                                );
                                Get.find<MainController>().goToInbox();
                              } else {
                                Get.toNamed(AppRoutes.chats);
                              }
                            },
                            icon: const Icon(
                              Iconsax.message_copy,
                              size: 16,
                            ),
                            label: const Text('Chat'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              backgroundColor: cs.surfaceContainerLow,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Divider(color: cs.outlineVariant, height: 1),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  Iconsax.car_copy,
                                  color: cs.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ride.vehicleModel,
                                        style: textTheme.labelMedium,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        ride.vehiclePlate,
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
                                const Icon(
                                  Iconsax.shield_tick,
                                  color: AppColors.success,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'ID & DL Verified',
                                        style: textTheme.labelMedium,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'Instant booking',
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
                            '${ride.seatsLeft} seats available • ₹${ride.priceInr} / seat',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _CircleStepBtn(
                            icon: Iconsax.minus_copy,
                            onTap: () {
                              if (_seatsToBook > 1) {
                                setState(() => _seatsToBook--);
                              }
                            },
                          ),
                          SizedBox(
                            width: 34,
                            child: Text(
                              '$_seatsToBook',
                              textAlign: TextAlign.center,
                              style: textTheme.titleMedium,
                            ),
                          ),
                          _CircleStepBtn(
                            icon: Iconsax.add_copy,
                            onTap: () {
                              if (_seatsToBook < ride.seatsLeft) {
                                setState(() => _seatsToBook++);
                              }
                            },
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
                      '₹$totalFare',
                      style: textTheme.headlineMedium,
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Requested $_seatsToBook ${_seatsToBook == 1 ? 'seat' : 'seats'} with ${ride.driverName}!',
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                      if (Get.isRegistered<MainController>()) {
                        Get.until(
                          (route) =>
                              route.settings.name == AppRoutes.main ||
                              route.isFirst,
                        );
                        Get.find<MainController>().goToYourRides();
                      }
                    },
                    child: Text(
                      'Request $_seatsToBook ${_seatsToBook == 1 ? 'seat' : 'seats'}',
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
