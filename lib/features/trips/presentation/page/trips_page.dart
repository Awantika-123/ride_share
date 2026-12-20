import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/core/utils/app_assets.dart';
import 'package:rides_sharing/features/location_search/presentation/page/location_search_page.dart';
import 'package:rides_sharing/features/main/presentation/controller/main_controller.dart';
import 'package:rides_sharing/features/rides/data/model/safar_ride_data.dart';

/// SafarShare Screen 2: Home & Ride Search (from Stitch HomeRideSearch.html).
class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  final TextEditingController _originController =
      TextEditingController(text: 'Lucknow, Charbagh');
  final TextEditingController _destinationController =
      TextEditingController(text: 'New Delhi, Anand Vihar');

  static const List<String> _dates = [
    'Today, 19 Dec',
    'Sat, 20 Dec',
    'Sun, 21 Dec',
    'Mon, 22 Dec',
  ];
  int _dateIdx = 0;
  int _seats = 1;

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  void _swapLocations() {
    final tmp = _originController.text;
    _originController.text = _destinationController.text;
    _destinationController.text = tmp;
    setState(() {});
  }

  Future<void> _pickLocation({required bool isOrigin}) async {
    final selected = await LocationSearchPage.open(
      title: isOrigin ? 'Leaving from' : 'Going to',
      hint: isOrigin
          ? 'Search pickup city or landmark'
          : 'Search destination city or landmark',
      initialQuery:
          isOrigin ? _originController.text : _destinationController.text,
      isOrigin: isOrigin,
      showCurrentLocation: isOrigin,
      oppositeLocation:
          isOrigin ? _destinationController.text : _originController.text,
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (isOrigin) {
        _originController.text = selected.fullLabel;
      } else {
        _destinationController.text = selected.fullLabel;
      }
    });
  }

  void _openAvailableRides() {
    Get.toNamed(
      AppRoutes.availableRides,
      arguments: {
        'from': _originController.text.trim().isEmpty
            ? 'Lucknow'
            : _originController.text.split(',').first.trim(),
        'to': _destinationController.text.trim().isEmpty
            ? 'New Delhi'
            : _destinationController.text.split(',').first.trim(),
        'date': _dates[_dateIdx],
        'seats': _seats,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero Banner Header
            Container(
              color: cs.primaryContainer,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: topPadding + 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerLowest,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Iconsax.car,
                                color: cs.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'SafarShare',
                              style: GoogleFonts.poppins(
                                color: cs.onPrimaryContainer,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        Material(
                          color: cs.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('No new notifications'),
                                ),
                              );
                            },
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Iconsax.notification_copy,
                                color: cs.onPrimary,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Your pick of rides at low prices',
                      style: GoogleFonts.poppins(
                        color: cs.onPrimaryContainer,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        height: 34 / 28,
                        letterSpacing: -0.25,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 144,
                    child: Image.asset(
                      AppAssets.heroCarpool,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: cs.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Floating Search Card overlapping hero
            Transform.translate(
              offset: const Offset(0, -24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchCard(cs, textTheme),
                    const SizedBox(height: 24),

                    // Recent searches section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Recent searches', style: textTheme.titleMedium),
                        Text(
                          'Exact & stopover matches',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...SafarShareData.recentSearches.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _RecentRouteCard(
                          item: item,
                          onTap: () {
                            _originController.text = item.fromFull;
                            _destinationController.text = item.toFull;
                            setState(() {});
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Driver Callout Banner
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Driving between cities?',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: cs.onSecondaryContainer,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Offer empty seats and share fuel costs with verified passengers.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: cs.onSecondaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () {
                              if (Get.isRegistered<MainController>()) {
                                Get.find<MainController>().goToPublish();
                              } else {
                                Get.toNamed(AppRoutes.publishRide);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 18),
                            ),
                            child: const Text('Publish'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchCard(ColorScheme cs, TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cs.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Leaving from', style: textTheme.labelSmall),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _originController,
                    readOnly: true,
                    onTap: () => _pickLocation(isOrigin: true),
                    style: textTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'City, locality, or landmark',
                      prefixIcon: Icon(
                        Iconsax.record_circle_copy,
                        color: cs.primary,
                        size: 20,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          _originController.text = 'Lucknow, Gomti Nagar';
                          setState(() {});
                        },
                        icon: Icon(
                          Iconsax.gps_copy,
                          color: cs.primary,
                          size: 18,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('Going to', style: textTheme.labelSmall),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _destinationController,
                    readOnly: true,
                    onTap: () => _pickLocation(isOrigin: false),
                    style: textTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'City, locality, or landmark',
                      prefixIcon: Icon(
                        Iconsax.location,
                        color: cs.tertiary,
                        size: 20,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                right: 12,
                top: 66,
                child: Material(
                  color: cs.surfaceContainerLowest,
                  elevation: 2,
                  shadowColor: Colors.black.withValues(alpha: 0.12),
                  shape: CircleBorder(
                    side: BorderSide(color: cs.outlineVariant),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _swapLocations,
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Iconsax.arrow_swap_copy,
                        color: cs.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Date & Seats Row
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    setState(() {
                      _dateIdx = (_dateIdx + 1) % _dates.length;
                    });
                  },
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Iconsax.calendar_copy,
                          color: cs.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Date',
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 10.5,
                                ),
                              ),
                              Text(
                                _dates[_dateIdx],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Iconsax.user_copy,
                              color: cs.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '$_seats ${_seats == 1 ? 'seat' : 'seats'}',
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StepperBtn(
                            icon: Iconsax.minus_copy,
                            onTap: () {
                              if (_seats > 1) setState(() => _seats--);
                            },
                          ),
                          const SizedBox(width: 4),
                          _StepperBtn(
                            icon: Iconsax.add_copy,
                            onTap: () {
                              if (_seats < 4) setState(() => _seats++);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Primary Search CTA
          ElevatedButton.icon(
            onPressed: _openAvailableRides,
            icon: const Icon(Iconsax.search_normal_copy, size: 20),
            label: const Text('Search rides'),
          ),
        ],
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  const _StepperBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLowest,
      shape: CircleBorder(side: BorderSide(color: cs.outlineVariant)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(icon, size: 16, color: cs.onSurface),
        ),
      ),
    );
  }
}

class _RecentRouteCard extends StatelessWidget {
  const _RecentRouteCard({required this.item, required this.onTap});

  final SafarRecentSearch item;
  final VoidCallback onTap;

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
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.isStopover ? Iconsax.routing_copy : Iconsax.clock_copy,
                  color: cs.onSecondaryContainer,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(item.subtitle, style: textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(
                Iconsax.arrow_right_3_copy,
                color: cs.onSurfaceVariant,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
