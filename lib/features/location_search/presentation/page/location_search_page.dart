import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/features/location_search/data/model/location_item.dart';

import '../controller/location_controller.dart';

/// Full-screen theme-aware location picker used by Search and Publish tabs.
class LocationSearchPage extends BaseWidget<LocationController> {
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
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    final isLight = theme.brightness == Brightness.light;
    final accentTextColor = isLight ? cs.tertiary : cs.primary;
    final fieldIconColor = controller.args.isOrigin
        ? accentTextColor
        : cs.tertiary;
    final fieldIcon = controller.args.isOrigin
        ? Iconsax.record_circle_copy
        : Iconsax.location;

    return Obx(() {
      final matches = controller.results;
      final recents = controller.recentLocations;
      final queryText = controller.query.value;
      final showIdleSections = controller.showIdleSections;
      final isSearching = controller.isSearching.value;
      final errorMessage = controller.errorMessage.value;
      final showCustomOption = controller.showCustomOption;

      return Column(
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
              border: Border(bottom: BorderSide(color: cs.outlineVariant)),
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
                            controller.args.title,
                            style: textTheme.titleLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (controller.args.oppositeLocation != null &&
                              controller.args.oppositeLocation!
                                  .trim()
                                  .isNotEmpty)
                            Text(
                              controller.args.isOrigin
                                  ? 'Heading to ${controller.args.oppositeLocation}'
                                  : 'From ${controller.args.oppositeLocation}',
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
                            controller.args.isOrigin
                                ? Iconsax.routing_copy
                                : Iconsax.flag_copy,
                            size: 14,
                            color: cs.onSecondaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            controller.args.isOrigin ? 'Pickup' : 'Drop',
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
                    controller: controller.searchController,
                    focusNode: controller.searchFocusNode,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: controller.onQueryChanged,
                    onSubmitted: (_) => controller.submitCustomQuery(context),
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: controller.args.initialQuery.trim().isNotEmpty
                          ? 'Current: ${controller.args.initialQuery.trim()}'
                          : controller.args.hint,
                      prefixIcon: Icon(
                        fieldIcon,
                        color: fieldIconColor,
                        size: 20,
                      ),
                      suffixIcon: isSearching
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: accentTextColor,
                                  ),
                                ),
                                if (queryText.isNotEmpty)
                                  IconButton(
                                    onPressed: controller.clearQuery,
                                    tooltip: 'Clear',
                                    icon: Icon(
                                      Iconsax.close_circle_copy,
                                      color: cs.onSurfaceVariant,
                                      size: 20,
                                    ),
                                  )
                                else
                                  const SizedBox(width: 14),
                              ],
                            )
                          : queryText.isNotEmpty
                          ? IconButton(
                              onPressed: controller.clearQuery,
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
              ],
            ),
          ),

          // Scrollable Results & Suggestions
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                // Custom typed query tile alongside partial API matches
                if (showCustomOption && matches.isNotEmpty) ...[
                  _CustomLocationTile(
                    query: queryText,
                    onTap: () => controller.submitCustomQuery(context),
                  ),
                  const SizedBox(height: 16),
                ],

                if (showIdleSections) ...[
                  if (recents.isNotEmpty) ...[
                    _SectionHeader(
                      title: 'Recent locations',
                      actionLabel: 'Clear',
                      onAction: controller.clearRecents,
                    ),
                    const SizedBox(height: 8),
                    _GroupedLocationCard(
                      items: recents,
                      query: '',
                      leadingIcon: Iconsax.clock_copy,
                      isRecent: true,
                      isSameAsOpposite: controller.isSameAsOpposite,
                      onSelect: (item) =>
                          controller.selectLocation(context, item),
                    ),
                  ] else
                    baseEmptyState(
                      title: 'Search a city or landmark',
                      subtitle:
                          'Start typing to fetch live pickup and drop locations.',
                      icon: Iconsax.search_normal_copy,
                    ),
                ] else ...[
                  _SectionHeader(
                    title: 'Matching locations',
                    subtitle: isSearching
                        ? 'Searching...'
                        : errorMessage.isNotEmpty
                        ? null
                        : '${matches.length} found',
                  ),
                  const SizedBox(height: 8),
                  if (errorMessage.isNotEmpty && !isSearching)
                    _ErrorSearchState(
                      message: errorMessage,
                      onRetry: controller.retrySearch,
                    )
                  else if (matches.isNotEmpty)
                    _GroupedLocationCard(
                      items: matches,
                      query: queryText,
                      leadingIcon: controller.args.isOrigin
                          ? Iconsax.record_circle_copy
                          : Iconsax.location_copy,
                      isSameAsOpposite: controller.isSameAsOpposite,
                      onSelect: (item) =>
                          controller.selectLocation(context, item),
                    )
                  else if (!isSearching)
                    _EmptySearchState(
                      query: controller.activeSearchTerm,
                      accentColor: accentTextColor,
                      onUseCustom: () => controller.submitCustomQuery(context),
                    ),
                ],
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _ErrorSearchState extends StatelessWidget {
  const _ErrorSearchState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
              color: cs.errorContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(Iconsax.warning_2_copy, size: 24, color: cs.error),
          ),
          const SizedBox(height: 12),
          Text(
            'Could not load locations',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Iconsax.refresh_copy, size: 18),
            label: const Text('Retry'),
          ),
        ],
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

class _CustomLocationTile extends StatelessWidget {
  const _CustomLocationTile({required this.query, required this.onTap});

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
              Icon(Iconsax.arrow_right_3_copy, size: 18, color: accentColor),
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
                Divider(height: 1, indent: 66, color: cs.outlineVariant),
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

    final titleStyle =
        textTheme.titleMedium?.copyWith(fontSize: 15, color: cs.onSurface) ??
        TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600);

    final subtitleStyle =
        textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant) ??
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
                color: isRecent ? cs.onSecondaryContainer : cs.onSurfaceVariant,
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
