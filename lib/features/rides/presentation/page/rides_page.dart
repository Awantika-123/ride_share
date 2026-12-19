import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/core/utils/app_assets.dart';
import 'package:rides_sharing/features/main/presentation/controller/main_controller.dart';

/// SafarShare Screen 6: Your Rides (from Stitch YourRides.html).
class RidesPage extends StatefulWidget {
  const RidesPage({super.key});

  @override
  State<RidesPage> createState() => _RidesPageState();
}

class _RidesPageState extends State<RidesPage> {
  int _selectedTab = 0; // 0: Booked, 1: Published
  String? _requestStatus; // null | 'accepted' | 'declined'

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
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
                        '1 upcoming',
                        style: textTheme.labelSmall?.copyWith(
                          color: cs.primary,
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
                        label: 'Booked (1)',
                        selected: _selectedTab == 0,
                        onTap: () => setState(() => _selectedTab = 0),
                      ),
                    ),
                    Expanded(
                      child: _TabButton(
                        label: 'Published (1)',
                        selected: _selectedTab == 1,
                        onTap: () => setState(() => _selectedTab = 1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: _selectedTab == 0
                  ? _buildBookedPanel(cs, textTheme)
                  : _buildPublishedPanel(cs, textTheme),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBookedPanel(ColorScheme cs, TextTheme textTheme) {
    return [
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Iconsax.tick_circle,
                        color: Colors.white,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Confirmed',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '#SS-4829',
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
                Text('Lucknow → New Delhi', style: textTheme.titleMedium),
                Text('₹850', style: textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Today, 19 Dec • 06:30 AM • 1 seat',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Divider(color: cs.outlineVariant, height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 16,
                      backgroundImage: AssetImage(AppAssets.driverRohit),
                    ),
                    const SizedBox(width: 8),
                    Text('Driver: Rohit Verma', style: textTheme.labelMedium),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    if (Get.isRegistered<MainController>()) {
                      Get.find<MainController>().goToInbox();
                    }
                  },
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Message'),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Text(
        'Past rides',
        style: textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
      ),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Jaipur → Gurugram', style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text('12 Dec • Completed • ₹550', style: textTheme.bodySmall),
              ],
            ),
            Text(
              'Rate 5★',
              style: textTheme.labelMedium?.copyWith(color: cs.primary),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildPublishedPanel(ColorScheme cs, TextTheme textTheme) {
    return [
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lucknow → New Delhi',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Sat, 20 Dec • 07:00 AM • 3 seats left',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '₹850',
                  style: textTheme.titleMedium?.copyWith(color: cs.primary),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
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
                          'New request • Ananya Gupta',
                          style: textTheme.labelMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '1 seat (Kanpur → Agra)',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.warning,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_requestStatus == null)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() => _requestStatus = 'accepted');
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                            ),
                            child: const Text('Accept'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() => _requestStatus = 'declined');
                            },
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
                        color: _requestStatus == 'accepted'
                            ? AppColors.success.withValues(alpha: 0.12)
                            : cs.errorContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _requestStatus == 'accepted'
                            ? 'Request accepted'
                            : 'Request declined',
                        style: textTheme.labelMedium?.copyWith(
                          color: _requestStatus == 'accepted'
                              ? AppColors.success
                              : cs.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ];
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
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? cs.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: selected ? cs.primary : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
