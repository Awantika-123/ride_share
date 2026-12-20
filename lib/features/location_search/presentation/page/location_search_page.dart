import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/features/location_search/data/model/location_item.dart';

/// Full-screen theme-aware location picker used by Search and Publish tabs.
class LocationSearchPage extends StatefulWidget {
  const LocationSearchPage({super.key});

  /// Opens [LocationSearchPage] via GetX routing and returns the chosen place.
  static Future<LocationItem?> open({
    String title = 'Select location',
    String hint = 'Search city, locality, or landmark',
    String initialQuery = '',
    bool isOrigin = true,
    bool showCurrentLocation = true,
    String? oppositeLocation,
  }) async {
    final result = await Get.toNamed(
      AppRoutes.locationSearch,
      arguments: LocationSearchArgs(
        title: title,
        hint: hint,
        initialQuery: initialQuery,
        isOrigin: isOrigin,
        showCurrentLocation: showCurrentLocation,
        oppositeLocation: oppositeLocation,
      ),
    );
    return result is LocationItem ? result : null;
  }

  @override
  State<LocationSearchPage> createState() => _LocationSearchPageState();
}

class _LocationSearchPageState extends State<LocationSearchPage> {
  late final LocationSearchArgs _args;
  late final TextEditingController _searchController;
  final FocusNode _searchFocusNode = FocusNode();

  String _query = '';
  String? _selectedCityChip;

  @override
  void initState() {
    super.initState();
    final rawArgs = Get.arguments;
    if (rawArgs is LocationSearchArgs) {
      _args = rawArgs;
    } else if (rawArgs is Map) {
      _args = LocationSearchArgs(
        title: (rawArgs['title'] as String?) ?? 'Select location',
        hint: (rawArgs['hint'] as String?) ??
            'Search city, locality, or landmark',
        initialQuery: (rawArgs['initialQuery'] as String?) ?? '',
        isOrigin: (rawArgs['isOrigin'] as bool?) ?? true,
        showCurrentLocation: (rawArgs['showCurrentLocation'] as bool?) ?? true,
        oppositeLocation: rawArgs['oppositeLocation'] as String?,
      );
    } else {
      _args = const LocationSearchArgs();
    }

    _searchController = TextEditingController();
    _query = '';
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() {
      _query = value.trim();
      if (_query.isNotEmpty) {
        _selectedCityChip = null;
      }
    });
  }

  void _clearQuery() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCityChip = null;
    });
    _searchFocusNode.requestFocus();
  }

  void _selectLocation(LocationItem item) {
    LocationSearchData.addRecent(item);
    FocusScope.of(context).unfocus();
    Get.back(result: item);
  }

  void _submitCustomQuery() {
    if (_query.isEmpty) return;
    final exactMatch = LocationSearchData.allLocations.firstWhereOrNull(
      (item) => item.fullLabel.toLowerCase() == _query.toLowerCase(),
    );
    _selectLocation(exactMatch ?? LocationItem.custom(_query));
  }

  bool _isSameAsOpposite(LocationItem item) {
    final opp = _args.oppositeLocation?.trim().toLowerCase();
    if (opp == null || opp.isEmpty) return false;
    return item.fullLabel.toLowerCase() == opp;
  }

  List<LocationItem> get _filteredLocations {
    if (_selectedCityChip != null) {
      return LocationSearchData.allLocations
          .where(
            (item) =>
                item.city.toLowerCase() == _selectedCityChip!.toLowerCase(),
          )
          .toList();
    }
    return LocationSearchData.allLocations
        .where((item) => item.matches(_query))
        .toList();
  }

  bool get _hasExactMatch => LocationSearchData.allLocations.any(
        (item) =>
            item.fullLabel.toLowerCase() == _query.toLowerCase() ||
            item.city.toLowerCase() == _query.toLowerCase(),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final accentTextColor = isLight ? cs.tertiary : cs.primary;
    final fieldIconColor = _args.isOrigin ? accentTextColor : cs.tertiary;
    final fieldIcon =
        _args.isOrigin ? Iconsax.record_circle_copy : Iconsax.location;

    final matches = _filteredLocations;
    final recents = LocationSearchData.recentLocations;
    final showIdleSections = _query.isEmpty && _selectedCityChip == null;
    final showCustomOption = _query.length >= 2 && !_hasExactMatch;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          // Sticky Search Header
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              left: 8,
              right: 16,
              bottom: 14,
            ),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              border: Border(
                bottom: BorderSide(color: cs.outlineVariant),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isLight ? 0.04 : 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Bar Row
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Get.back(),
                      tooltip: 'Back',
                      icon: Icon(
                        Iconsax.arrow_left_2_copy,
                        color: cs.onSurface,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _args.title,
                            style: textTheme.titleLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (_args.oppositeLocation != null &&
                              _args.oppositeLocation!.trim().isNotEmpty)
                            Text(
                              _args.isOrigin
                                  ? 'Heading to ${_args.oppositeLocation}'
                                  : 'From ${_args.oppositeLocation}',
                              style: textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _args.isOrigin
                                ? Iconsax.routing_copy
                                : Iconsax.flag_copy,
                            size: 14,
                            color: cs.onSecondaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _args.isOrigin ? 'Pickup' : 'Drop',
                            style: textTheme.labelSmall?.copyWith(
                              color: cs.onSecondaryContainer,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Search Text Field
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: _onQueryChanged,
                    onSubmitted: (_) => _submitCustomQuery(),
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: _args.initialQuery.trim().isNotEmpty
                          ? 'Current: ${_args.initialQuery.trim()}'
                          : _args.hint,
                      prefixIcon: Icon(
                        fieldIcon,
                        color: fieldIconColor,
                        size: 20,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: _clearQuery,
                              tooltip: 'Clear',
                              icon: Icon(
                                Iconsax.close_circle_copy,
                                color: cs.onSurfaceVariant,
                                size: 20,
                              ),
                            )
                          : Icon(
                              Iconsax.search_normal_copy,
                              color: cs.onSurfaceVariant,
                              size: 18,
                            ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),

                // Quick City Chips
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: LocationSearchData.quickCities.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final city = LocationSearchData.quickCities[index];
                        final isSelected = _selectedCityChip == city;
                        return _CityQuickChip(
                          label: city,
                          selected: isSelected,
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedCityChip = null;
                              } else {
                                _selectedCityChip = city;
                                _query = '';
                                _searchController.clear();
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Results & Suggestions
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                // Use Current Location Action (when browsing suggestions)
                if (_args.showCurrentLocation && showIdleSections) ...[
                  _CurrentLocationTile(
                    item: LocationSearchData.currentLocation,
                    onTap: () =>
                        _selectLocation(LocationSearchData.currentLocation),
                  ),
                  const SizedBox(height: 16),
                ],

                // Custom typed query tile alongside partial preset matches
                if (showCustomOption && matches.isNotEmpty) ...[
                  _CustomLocationTile(
                    query: _query,
                    onTap: _submitCustomQuery,
                  ),
                  const SizedBox(height: 16),
                ],

                if (showIdleSections) ...[
                  // Recent Locations
                  if (recents.isNotEmpty) ...[
                    _SectionHeader(
                      title: 'Recent locations',
                      actionLabel: 'Clear',
                      onAction: () {
                        setState(() => LocationSearchData.clearRecents());
                      },
                    ),
                    const SizedBox(height: 8),
                    _GroupedLocationCard(
                      items: recents,
                      query: '',
                      leadingIcon: Iconsax.clock_copy,
                      isRecent: true,
                      isSameAsOpposite: _isSameAsOpposite,
                      onSelect: _selectLocation,
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Popular Cities & Landmarks
                  const _SectionHeader(
                    title: 'Popular cities & landmarks',
                    subtitle: 'Major pickup hubs',
                  ),
                  const SizedBox(height: 8),
                  _GroupedLocationCard(
                    items: LocationSearchData.allLocations
                        .where((e) => e.isPopular)
                        .toList(),
                    query: '',
                    leadingIcon: Iconsax.location_copy,
                    isSameAsOpposite: _isSameAsOpposite,
                    onSelect: _selectLocation,
                  ),
                ] else ...[
                  _SectionHeader(
                    title: _selectedCityChip != null
                        ? 'Locations in $_selectedCityChip'
                        : 'Matching locations',
                    subtitle: '${matches.length} found',
                    actionLabel:
                        _selectedCityChip != null ? 'Show all' : null,
                    onAction: _selectedCityChip != null
                        ? () => setState(() => _selectedCityChip = null)
                        : null,
                  ),
                  const SizedBox(height: 8),
                  if (matches.isNotEmpty)
                    _GroupedLocationCard(
                      items: matches,
                      query: _query,
                      leadingIcon: _args.isOrigin
                          ? Iconsax.record_circle_copy
                          : Iconsax.location_copy,
                      isSameAsOpposite: _isSameAsOpposite,
                      onSelect: _selectLocation,
                    )
                  else
                    _EmptySearchState(
                      query: _query,
                      accentColor: accentTextColor,
                      onUseCustom: _submitCustomQuery,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CityQuickChip extends StatelessWidget {
  const _CityQuickChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 28),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(actionLabel!),
          )
        else if (subtitle != null)
          Text(
            subtitle!,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
      ],
    );
  }
}

class _CurrentLocationTile extends StatelessWidget {
  const _CurrentLocationTile({
    required this.item,
    required this.onTap,
  });

  final LocationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: cs.secondaryContainer,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: cs.primary.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cs.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Iconsax.gps_copy,
                  color: cs.onPrimary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Use current location',
                      style: textTheme.labelLarge?.copyWith(
                        color: cs.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.fullLabel} • GPS',
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSecondaryContainer.withValues(alpha: 0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Iconsax.arrow_right_3_copy,
                size: 18,
                color: cs.onSecondaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomLocationTile extends StatelessWidget {
  const _CustomLocationTile({
    required this.query,
    required this.onTap,
  });

  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final accentColor = isLight ? cs.tertiary : cs.primary;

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
            border: Border.all(
              color: cs.primary.withValues(alpha: 0.7),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Iconsax.add_circle_copy,
                  color: accentColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Use "$query"',
                      style: textTheme.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Continue with custom pickup or drop point',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                Iconsax.arrow_right_3_copy,
                size: 18,
                color: accentColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupedLocationCard extends StatelessWidget {
  const _GroupedLocationCard({
    required this.items,
    required this.query,
    required this.leadingIcon,
    required this.isSameAsOpposite,
    required this.onSelect,
    this.isRecent = false,
  });

  final List<LocationItem> items;
  final String query;
  final IconData leadingIcon;
  final bool Function(LocationItem item) isSameAsOpposite;
  final ValueChanged<LocationItem> onSelect;
  final bool isRecent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          return Column(
            children: [
              if (index > 0)
                Divider(
                  height: 1,
                  indent: 66,
                  color: cs.outlineVariant,
                ),
              _LocationTile(
                item: item,
                query: query,
                leadingIcon: leadingIcon,
                isRecent: isRecent,
                isOpposite: isSameAsOpposite(item),
                onTap: () => onSelect(item),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _LocationTile extends StatelessWidget {
  const _LocationTile({
    required this.item,
    required this.query,
    required this.leadingIcon,
    required this.isRecent,
    required this.isOpposite,
    required this.onTap,
  });

  final LocationItem item;
  final String query;
  final IconData leadingIcon;
  final bool isRecent;
  final bool isOpposite;
  final VoidCallback onTap;

  TextSpan _buildHighlightedText({
    required String text,
    required String query,
    required TextStyle baseStyle,
    required Color highlightColor,
  }) {
    final q = query.trim();
    if (q.isEmpty) {
      return TextSpan(text: text, style: baseStyle);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = q.toLowerCase();
    final matchIndex = lowerText.indexOf(lowerQuery);
    if (matchIndex < 0) {
      return TextSpan(text: text, style: baseStyle);
    }

    final before = text.substring(0, matchIndex);
    final match = text.substring(matchIndex, matchIndex + q.length);
    final after = text.substring(matchIndex + q.length);

    return TextSpan(
      children: [
        if (before.isNotEmpty) TextSpan(text: before, style: baseStyle),
        TextSpan(
          text: match,
          style: baseStyle.copyWith(
            color: highlightColor,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (after.isNotEmpty) TextSpan(text: after, style: baseStyle),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final highlightColor = isLight ? cs.tertiary : cs.primary;

    final titleStyle = textTheme.titleMedium?.copyWith(
          fontSize: 15,
          color: cs.onSurface,
        ) ??
        TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600);

    final subtitleStyle = textTheme.bodySmall?.copyWith(
          color: cs.onSurfaceVariant,
        ) ??
        TextStyle(color: cs.onSurfaceVariant, fontSize: 12);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isRecent
                    ? cs.secondaryContainer
                    : cs.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: Icon(
                leadingIcon,
                size: 18,
                color: isRecent
                    ? cs.onSecondaryContainer
                    : cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: _buildHighlightedText(
                      text: item.city,
                      query: query,
                      baseStyle: titleStyle,
                      highlightColor: highlightColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: _buildHighlightedText(
                      text: item.subtitle,
                      query: query,
                      baseStyle: subtitleStyle,
                      highlightColor: highlightColor,
                    ),
                  ),
                ],
              ),
            ),
            if (isOpposite)
              Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Selected',
                  style: textTheme.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontSize: 10.5,
                  ),
                ),
              ),
            Icon(
              Iconsax.arrow_right_3_copy,
              color: cs.onSurfaceVariant,
              size: 17,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState({
    required this.query,
    required this.accentColor,
    required this.onUseCustom,
  });

  final String query;
  final Color accentColor;
  final VoidCallback onUseCustom;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: cs.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Iconsax.location_cross_copy,
              size: 24,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No saved places match "$query"',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Try another city or landmark, or continue with your entered location.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onUseCustom,
            icon: const Icon(Iconsax.tick_circle_copy, size: 18),
            label: Text('Select "$query"'),
          ),
        ],
      ),
    );
  }
}
