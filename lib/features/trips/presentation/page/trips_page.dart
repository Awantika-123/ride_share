import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/core/utils/app_assets.dart';
import 'package:rides_sharing/features/location_search/data/model/location_item.dart';
import 'package:rides_sharing/features/location_search/presentation/page/location_search_page.dart';
import 'package:rides_sharing/features/main/presentation/controller/main_controller.dart';

class _SessionRecentSearch {
  const _SessionRecentSearch({
    required this.origin,
    required this.destination,
  });

  final LocationItem origin;
  final LocationItem destination;
}

/// Home & Ride Search tab with real Location Search, Date Picker dialog,
/// and coordinate forwarding to `GET /rides/search`.
class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();

  LocationItem? _originLocation;
  LocationItem? _destinationLocation;
  DateTime _selectedDate = DateTime.now();
  int _seats = 1;

  static final List<_SessionRecentSearch> _recentSearches = [];

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  String get _apiDate {
    final d = _selectedDate;
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  String get _formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final dayMonth = '${_selectedDate.day} ${months[_selectedDate.month - 1]}';
    final diff = selected.difference(today).inDays;
    if (diff == 0) return 'Today, $dayMonth';
    if (diff == 1) return 'Tomorrow, $dayMonth';
    return '${weekdays[_selectedDate.weekday - 1]}, $dayMonth';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final initial = _selectedDate.isBefore(firstDate)
        ? firstDate
        : _selectedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 180)),
      helpText: 'Select riding date',
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDate = picked);
  }

  void _swapLocations() {
    final tmpText = _originController.text;
    _originController.text = _destinationController.text;
    _destinationController.text = tmpText;

    final tmpLoc = _originLocation;
    _originLocation = _destinationLocation;
    _destinationLocation = tmpLoc;
    setState(() {});
  }

  Future<void> _pickLocation({required bool isOrigin}) async {
    final selected = await LocationSearchPage.open(
      title: isOrigin ? 'Leaving from' : 'Going to',
      hint: isOrigin
          ? 'Search pickup city or landmark'
          : 'Search destination city or landmark',
      initialQuery: isOrigin
          ? _originController.text
          : _destinationController.text,
      isOrigin: isOrigin,
      showCurrentLocation: isOrigin,
      oppositeLocation: isOrigin
          ? _destinationController.text
          : _originController.text,
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (isOrigin) {
        _originLocation = selected;
        _originController.text = selected.fullLabel;
      } else {
        _destinationLocation = selected;
        _destinationController.text = selected.fullLabel;
      }
    });
  }

  void _openAvailableRides() {
    final origin = _originLocation;
    final destination = _destinationLocation;
    if (origin == null || destination == null) {
      CustomSnackBar.showWarning(
        message: 'Please select both pickup and destination locations.',
      );
      return;
    }
    if (!origin.hasCoordinates || !destination.hasCoordinates) {
      CustomSnackBar.showWarning(
        message: 'Please select valid locations from the search suggestions.',
      );
      return;
    }

    setState(() {
      _recentSearches.removeWhere(
        (item) =>
            item.origin.fullLabel == origin.fullLabel &&
            item.destination.fullLabel == destination.fullLabel,
      );
      _recentSearches.insert(
        0,
        _SessionRecentSearch(origin: origin, destination: destination),
      );
      if (_recentSearches.length > 5) {
        _recentSearches.removeLast();
      }
    });

    Get.toNamed(
      AppRoutes.availableRides,
      arguments: {
        'from': origin.city,
        'to': destination.city,
        'origin_lat': origin.lat,
        'origin_lng': origin.lng,
        'destination_lat': destination.lat,
        'destination_lng': destination.lng,
        'date': _apiDate,
        'date_label': _formattedDate,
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
                        Container(
                          height: 42,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Image.asset(
                            AppAssets.appLogo,
                            height: 34,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Material(
                          color: cs.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              CustomSnackBar.showInfo(
                                message: 'No new notifications',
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
                      errorBuilder: (_, _, _) => Container(color: cs.primary),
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
                    if (_recentSearches.isNotEmpty) ...[
                      const SizedBox(height: 24),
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
                      ..._recentSearches.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _RecentRouteCard(
                            item: item,
                            onTap: () {
                              setState(() {
                                _originLocation = item.origin;
                                _destinationLocation = item.destination;
                                _originController.text = item.origin.fullLabel;
                                _destinationController.text =
                                    item.destination.fullLabel;
                              });
                            },
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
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
                      hintText: 'Select pickup city or landmark',
                      prefixIcon: Icon(
                        Iconsax.record_circle_copy,
                        color: cs.primary,
                        size: 20,
                      ),
                      suffixIcon: _originController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                setState(() {
                                  _originLocation = null;
                                  _originController.clear();
                                });
                              },
                              icon: Icon(
                                Iconsax.close_circle_copy,
                                color: cs.onSurfaceVariant,
                                size: 18,
                              ),
                            )
                          : null,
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
                      hintText: 'Select destination city or landmark',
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

          // Date Picker & Seats Row
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _pickDate,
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
                                _formattedDate,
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

  final _SessionRecentSearch item;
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
                  Iconsax.clock_copy,
                  color: cs.onSecondaryContainer,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.origin.city} → ${item.destination.city}',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.origin.fullLabel} • ${item.destination.fullLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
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
