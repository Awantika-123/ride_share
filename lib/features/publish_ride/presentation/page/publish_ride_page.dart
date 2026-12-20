import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/location_search/presentation/page/location_search_page.dart';
import 'package:rides_sharing/features/main/presentation/controller/main_controller.dart';

/// SafarShare Screen 5: Publish a Ride (from Stitch PublishRide.html).
class PublishRidePage extends StatefulWidget {
  const PublishRidePage({super.key});

  @override
  State<PublishRidePage> createState() => _PublishRidePageState();
}

class _PublishRidePageState extends State<PublishRidePage> {
  final TextEditingController _originController =
      TextEditingController(text: 'Lucknow, Gomti Nagar');
  final TextEditingController _destinationController =
      TextEditingController(text: 'New Delhi, Anand Vihar');
  final TextEditingController _dateController =
      TextEditingController(text: 'Sat, 20 Dec');
  final TextEditingController _timeController =
      TextEditingController(text: '07:00 AM');

  final List<String> _stopovers = ['Kanpur', 'Agra'];
  int _seats = 3;
  int _price = 850;

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _pickLocation({required bool isOrigin}) async {
    final selected = await LocationSearchPage.open(
      title: isOrigin ? 'Starting location' : 'Destination',
      hint: isOrigin
          ? 'Search starting city or landmark'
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

  void _addStopoverDialog() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add stopover'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'City name (e.g. Noida)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                setState(() => _stopovers.add(text));
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(88, 40),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 14,
              left: 16,
              right: 16,
              bottom: 14,
            ),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              border: Border(bottom: BorderSide(color: cs.outlineVariant)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Publish a ride', style: textTheme.headlineMedium),
                      const SizedBox(height: 2),
                      Text(
                        'Share empty seats along your intercity route',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: cs.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Iconsax.routing_copy,
                    color: cs.onSecondaryContainer,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Route details card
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
                      Text('Route details', style: textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Text('Starting location', style: textTheme.labelSmall),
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
                          suffixIcon: Icon(
                            Iconsax.arrow_right_3_copy,
                            color: cs.onSurfaceVariant,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('Destination', style: textTheme.labelSmall),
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
                          suffixIcon: Icon(
                            Iconsax.arrow_right_3_copy,
                            color: cs.onSurfaceVariant,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Intermediate stopovers (optional)',
                        style: textTheme.labelSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ..._stopovers.map(
                            (stop) => Chip(
                              label: Text(
                                stop,
                                style: textTheme.labelMedium?.copyWith(
                                  color: cs.onSecondaryContainer,
                                ),
                              ),
                              backgroundColor: cs.secondaryContainer,
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                              deleteIcon: Icon(
                                Iconsax.close_circle_copy,
                                size: 16,
                                color: cs.onSecondaryContainer,
                              ),
                              onDeleted: () {
                                setState(() => _stopovers.remove(stop));
                              },
                            ),
                          ),
                          ActionChip(
                            avatar: Icon(
                              Iconsax.add_copy,
                              size: 16,
                              color: cs.primary,
                            ),
                            label: Text(
                              'Add stop',
                              style: textTheme.labelMedium?.copyWith(
                                color: cs.primary,
                              ),
                            ),
                            backgroundColor: cs.surfaceContainerLow,
                            side: BorderSide(color: cs.outlineVariant),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            onPressed: _addStopoverDialog,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Schedule & vehicle card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Schedule & vehicle', style: textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Date', style: textTheme.labelSmall),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: _dateController,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Departure', style: textTheme.labelSmall),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: _timeController,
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
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Iconsax.car_copy,
                              color: cs.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Maruti Swift Dzire',
                                    style: textTheme.labelMedium,
                                  ),
                                  Text(
                                    'UP 32 MK 4821',
                                    style: GoogleFonts.sourceCodePro(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'Change',
                              style: textTheme.labelMedium?.copyWith(
                                color: cs.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Seats & Price per seat card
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Available seats',
                                style: textTheme.titleMedium,
                              ),
                              Text(
                                'Max 2 in back recommended',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              _RoundBtn(
                                icon: Iconsax.minus_copy,
                                onTap: () {
                                  if (_seats > 1) setState(() => _seats--);
                                },
                              ),
                              SizedBox(
                                width: 32,
                                child: Text(
                                  '$_seats',
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              _RoundBtn(
                                icon: Iconsax.add_copy,
                                onTap: () {
                                  if (_seats < 6) setState(() => _seats++);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(color: cs.outlineVariant, height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Price per seat',
                                style: textTheme.titleMedium,
                              ),
                              Text(
                                'Recommended: ₹800 – ₹900',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              _RoundBtn(
                                icon: Iconsax.minus_copy,
                                onTap: () {
                                  if (_price > 200) {
                                    setState(() => _price -= 50);
                                  }
                                },
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '₹$_price',
                                style: textTheme.titleLarge?.copyWith(
                                  color: cs.primary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              _RoundBtn(
                                icon: Iconsax.add_copy,
                                onTap: () {
                                  if (_price < 3000) {
                                    setState(() => _price += 50);
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Publish CTA
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Ride published successfully!'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                    if (Get.isRegistered<MainController>()) {
                      Get.find<MainController>().goToYourRides();
                    }
                  },
                  icon: const Icon(Iconsax.send_2_copy, size: 20),
                  label: const Text('Publish ride'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({required this.icon, required this.onTap});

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
