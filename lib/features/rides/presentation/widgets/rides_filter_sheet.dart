import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/components/app_buttons.dart';

/// Immutable snapshot of all filter & sort options selected in [RidesFilterSheet].
class RidesFilterState {
  const RidesFilterState({
    this.sortBy = 'earliest',
    this.departureWindow = 'any',
    this.minSeats = 1,
    this.maxPrice = 3000,
    this.verifiedOnly = false,
    this.directOnly = false,
    this.selectedAmenities = const <String>{},
  });

  final String sortBy; // 'earliest' | 'price_low' | 'rating_high' | 'seats_high'
  final String departureWindow; // 'any' | 'before_6' | 'morning' | 'afternoon' | 'evening'
  final int minSeats;
  final double maxPrice;
  final bool verifiedOnly;
  final bool directOnly;
  final Set<String> selectedAmenities;

  static const double maxPriceLimit = 3000;
  static const double minPriceLimit = 200;

  int get activeFilterCount {
    int count = 0;
    if (departureWindow != 'any') count++;
    if (minSeats > 1) count++;
    if (maxPrice < maxPriceLimit) count++;
    if (verifiedOnly) count++;
    if (directOnly) count++;
    if (selectedAmenities.isNotEmpty) count += selectedAmenities.length;
    return count;
  }

  RidesFilterState copyWith({
    String? sortBy,
    String? departureWindow,
    int? minSeats,
    double? maxPrice,
    bool? verifiedOnly,
    bool? directOnly,
    Set<String>? selectedAmenities,
  }) {
    return RidesFilterState(
      sortBy: sortBy ?? this.sortBy,
      departureWindow: departureWindow ?? this.departureWindow,
      minSeats: minSeats ?? this.minSeats,
      maxPrice: maxPrice ?? this.maxPrice,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      directOnly: directOnly ?? this.directOnly,
      selectedAmenities: selectedAmenities ?? this.selectedAmenities,
    );
  }
}

/// Theme-aware bottom sheet for sorting and filtering available rides.
class RidesFilterSheet extends StatefulWidget {
  const RidesFilterSheet({
    super.key,
    required this.initial,
    required this.onApply,
  });

  final RidesFilterState initial;
  final ValueChanged<RidesFilterState> onApply;

  static Future<void> show(
    BuildContext context, {
    required RidesFilterState initial,
    required ValueChanged<RidesFilterState> onApply,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => RidesFilterSheet(initial: initial, onApply: onApply),
    );
  }

  @override
  State<RidesFilterSheet> createState() => _RidesFilterSheetState();
}

class _RidesFilterSheetState extends State<RidesFilterSheet> {
  late RidesFilterState _draft;

  static const _sortOptions = <(String, String, IconData)>[
    ('earliest', 'Earliest departure', Iconsax.clock_copy),
    ('price_low', 'Lowest price', Iconsax.money_copy),
    ('rating_high', 'Highest driver rating', Iconsax.star_1_copy),
    ('seats_high', 'Most seats available', Iconsax.people_copy),
  ];

  static const _timeWindows = <(String, String)>[
    ('any', 'Any time'),
    ('before_6', 'Before 6 AM'),
    ('morning', '6 AM – 12 PM'),
    ('afternoon', '12 PM – 6 PM'),
    ('evening', 'After 6 PM'),
  ];

  static const _amenities = <String>[
    'Instant booking',
    'AC',
    'Max 2 in back',
    'No smoking',
    'Pets welcome',
  ];

  @override
  void initState() {
    super.initState();
    _draft = widget.initial.copyWith(
      selectedAmenities: Set<String>.from(widget.initial.selectedAmenities),
    );
  }

  void _resetAll() {
    setState(() => _draft = const RidesFilterState());
  }

  void _toggleAmenity(String label) {
    final next = Set<String>.from(_draft.selectedAmenities);
    if (next.contains(label)) {
      next.remove(label);
    } else {
      next.add(label);
    }
    setState(() => _draft = _draft.copyWith(selectedAmenities: next));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final accentColor = isLight ? cs.tertiary : cs.primary;
    final priceLabel = _draft.maxPrice >= RidesFilterState.maxPriceLimit
        ? 'Any price'
        : 'Up to ₹${_draft.maxPrice.round()}';

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.86,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sort & filter', style: textTheme.headlineMedium),
                      Text(
                        _draft.activeFilterCount > 0
                            ? '${_draft.activeFilterCount} filter${_draft.activeFilterCount == 1 ? '' : 's'} selected'
                            : 'Customize your ride results',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: _resetAll,
                  style: TextButton.styleFrom(foregroundColor: accentColor),
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: cs.outlineVariant),

          // Scrollable options
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Sort By
                  Text('Sort by', style: textTheme.titleMedium),
                  const SizedBox(height: 10),
                  ..._sortOptions.map((opt) {
                    final selected = _draft.sortBy == opt.$1;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(sortBy: opt.$1),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? cs.secondaryContainer
                                : cs.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? cs.primary : cs.outlineVariant,
                              width: selected ? 1.4 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                opt.$3,
                                size: 18,
                                color: selected
                                    ? accentColor
                                    : cs.onSurfaceVariant,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  opt.$2,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ),
                              Icon(
                                selected
                                    ? Iconsax.tick_circle
                                    : Iconsax.record_copy,
                                size: 20,
                                color: selected
                                    ? accentColor
                                    : cs.outline,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),

                  // 2. Departure Time
                  Text('Departure time', style: textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _timeWindows.map((win) {
                      final selected = _draft.departureWindow == win.$1;
                      return _SelectChip(
                        label: win.$2,
                        selected: selected,
                        onTap: () => setState(
                          () => _draft =
                              _draft.copyWith(departureWindow: win.$1),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // 3. Price Range
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Max price per seat', style: textTheme.titleMedium),
                      Text(
                        priceLabel,
                        style: textTheme.labelLarge?.copyWith(
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: cs.primary,
                      inactiveTrackColor: cs.surfaceContainerHigh,
                      thumbColor: cs.primary,
                      overlayColor: cs.primary.withValues(alpha: 0.16),
                    ),
                    child: Slider(
                      value: _draft.maxPrice,
                      min: RidesFilterState.minPriceLimit,
                      max: RidesFilterState.maxPriceLimit,
                      divisions: 28,
                      onChanged: (val) => setState(
                        () => _draft = _draft.copyWith(maxPrice: val),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('₹200', style: textTheme.bodySmall),
                      Text('₹3,000+', style: textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 4. Minimum Seats
                  Text('Minimum seats available', style: textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [1, 2, 3, 4].map((count) {
                      final selected = _draft.minSeats == count;
                      return _SelectChip(
                        label: count == 1 ? 'Any' : '$count+ seats',
                        selected: selected,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(minSeats: count),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // 5. Trust & Route Toggles
                  Text('Trust & route', style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Material(
                    color: cs.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: cs.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: _draft.verifiedOnly,
                          onChanged: (v) => setState(
                            () => _draft = _draft.copyWith(verifiedOnly: v),
                          ),
                          title: Text(
                            'Verified drivers only',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'ID & licence checked profiles',
                            style: textTheme.bodySmall,
                          ),
                          activeThumbColor: cs.onPrimary,
                          activeTrackColor: cs.primary,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 2,
                          ),
                        ),
                        Divider(height: 1, color: cs.outlineVariant),
                        SwitchListTile(
                          value: _draft.directOnly,
                          onChanged: (v) => setState(
                            () => _draft = _draft.copyWith(directOnly: v),
                          ),
                          title: Text(
                            'Direct routes only',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'Hide rides with intermediate stopovers',
                            style: textTheme.bodySmall,
                          ),
                          activeThumbColor: cs.onPrimary,
                          activeTrackColor: cs.primary,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 6. Amenities / Preferences (static options)
                  Text('Ride preferences', style: textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _amenities.map((label) {
                      return _SelectChip(
                        label: label,
                        selected: _draft.selectedAmenities.contains(label),
                        onTap: () => _toggleAmenity(label),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          // Sticky Apply CTA
          Container(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(context).padding.bottom > 0
                  ? MediaQuery.of(context).padding.bottom + 8
                  : 16,
            ),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              border: Border(top: BorderSide(color: cs.outlineVariant)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    title: _draft.activeFilterCount > 0
                        ? 'Apply filters (${_draft.activeFilterCount})'
                        : 'Apply filters',
                    onTap: () {
                      widget.onApply(_draft);
                      Navigator.of(context).pop();
                    },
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

class _SelectChip extends StatelessWidget {
  const _SelectChip({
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
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? cs.primary : cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? cs.primary : cs.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: selected ? cs.onPrimary : cs.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
